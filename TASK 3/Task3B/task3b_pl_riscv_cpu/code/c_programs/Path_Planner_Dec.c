/*
* Logic Quest (LQ): Task 3A Path Planner with Decryption
*
* Computes the shortest path on the Logic Quest arena (nodes N1..N36), with the
* line weights of Figure 1 on the Task 3A page: straight line 5, ring arcs
* 7 / 11 / 15 / 19 (inner ring to outermost ring), wavy line N1-N36 100.
*
* Inputs : current_node, next_node, is_encrypted
*   current_node     : where the bot is, 1..36. The path starts here.
*                      At the first location the bot is in the start box, N35.
*   is_encrypted = 0 : next_node is a node number.
*                      Path: current_node -> next_node.
*   is_encrypted = 1 : next_node is the 8-byte encrypted code, encrypted with
*                      PRESENT-80.
*                      Path: current_node -> the drop node in the block.
*
* Decrypted code (8 bytes, byte 0 first):
*   byte 0     : done flag (1 = last block: no pick-up after this drop)
*   byte 1..5  : message, 5 ASCII characters (0x00 = no character)
*   byte 6     : next pick-up node 1..36 (not used when the done flag is 1)
*   byte 7     : drop node 1..36 for this block
*   e.g. message "HELLO", drop at N26, then pick up at N12
*        -> 00 48 45 4C 4C 4F 0C 1A = 0048454C4C4F0C1A
*
* Outputs:
*   is_encrypted = 0 : the path from current_node to next_node.
*   is_encrypted = 1 : the message (message[]) and the path from current_node
*                      to the drop node. When the done flag is 0, the inputs
*                      for the next run are written too:
*                          IS_ENCRYPTED = 0
*                          CURRENT_NODE = the drop node
*                          NEXT_NODE    = the next pick-up node
*                      When the done flag is 1, the inputs are left as they are.
*
* Output (PC), read by test.sh line by line:
*   is_encrypted = 0     is_encrypted = 1, done = 0     is_encrypted = 1, done = 1
*   35                   Message : HELLO                Message : BYE
*   ...                  7                              7
*   7                    ...                            ...
*                        26                             26
*                        Next current_node : 26         Done
*                        Next next_node : 12
*   The path is one node per line, first node first. The message line shows
*   the non-zero message bytes as characters. The code at the end of main
*   prints all of this from message[], path_planned[], idx and the inputs
*   written for the next run.
*
* Debug prints: start every debug line with "dbg:" (see Functions Usage
*   below). test.sh and the evaluator skip the lines that start with "dbg:".
*   Any other extra line counts as part of your output and makes it wrong.
*
* PRESENT-80 (the cipher used for the encrypted codes):
*   block 64 bits, key 80 bits = A1 B2 C3 D4 E5 F6 07 18 29 3A (PRESENT_KEY_* below),
*   31 rounds. See the Task 3A page for the full description of the encryption;
*   your program has to do the reverse.
*
* Data memory ranges (used on the RISC-V CPU, Task 3B):
*   0x02000000 .. 0x0200000F : inputs
*   0x02000010 .. 0x0200001F : outputs (0x0200001C = CPU_DONE)
*   0x02000020 and up        : working memory, stack at the top
*
* Inputs  : ENCRYPTED_HI (0x02000000)  encrypted block, bytes 0..3 (first 8 hex digits)
*           ENCRYPTED_LO (0x02000004)  encrypted block, bytes 4..7 (last 8 hex digits)
*           IS_ENCRYPTED (0x02000008)  0 or 1                            } written for
*           NEXT_NODE    (0x0200000C)  next node, when IS_ENCRYPTED = 0   } the next run
*           CURRENT_NODE (0x0200000D)  current node (where the bot is)    } when done = 0
* Outputs : MESSAGE_0..4 (0x02000010 .. 0x02000014)  message, block bytes 1..5
*           NODE_POINT   (0x02000018)  every node of the path, written in order
*           CPU_DONE     (0x0200001C)  = 1 when finished
*
* Make sure you don't change anything outside the "Add your code here" sections.
*/

#include <stdlib.h>
#include <stdbool.h>
#include <stdint.h>
#include <limits.h>

// PRESENT-80 key: A1 B2 C3 D4 E5 F6 07 18 29 3A
#define PRESENT_KEY_HI  0xA1B2C3D4   // key bits 79..48
#define PRESENT_KEY_MID 0xE5F60718   // key bits 47..16
#define PRESENT_KEY_LO  0x293A       // key bits 15..0

#ifdef __linux__ // for host pc

    #include <stdio.h>

    void _put_byte(char c) { putchar(c); }

    void _put_str(char *str) {
        while (*str) {
            _put_byte(*str++);
        }
    }

    void print_output(uint8_t num) {
        if (num == 0) {
            putchar('0'); // if the number is 0, directly print '0'
            _put_byte('\n');
            return;
        }

        // convert the integer to a string
        char buffer[20];
        uint8_t index = 0;

        while (num > 0) {
            buffer[index++] = '0' + num % 10; // convert the last digit to its character representation
            num /= 10;                        // move to the next digit
        }
        // print the characters in reverse order (from right to left)
        while (index > 0) { putchar(buffer[--index]); }
        _put_byte('\n');
    }

    void _put_value(uint8_t val) { print_output(val); }

    // print a 32-bit value as 8 hex digits and a newline (e.g. the decrypted block)
    void _put_hex(uint32_t val) { printf("%08X\n", (unsigned int)val); }

    // read 16 hex digits into two 32-bit words, returns 0 if the text is not 16 hex digits
    int read_block(const char *hex, uint32_t *hi, uint32_t *lo) {
        uint32_t word[2] = { 0, 0 };
        if (hex[0] == '0' && (hex[1] == 'x' || hex[1] == 'X')) hex += 2;
        for (int n = 0; n < 16; n++) {
            char c = hex[n];
            uint32_t d;
            if      (c >= '0' && c <= '9') d = c - '0';
            else if (c >= 'a' && c <= 'f') d = c - 'a' + 10;
            else if (c >= 'A' && c <= 'F') d = c - 'A' + 10;
            else return 0;
            word[n >> 3] = (word[n >> 3] << 4) | d;
        }
        if (hex[16] != '\0') return 0;
        *hi = word[0];
        *lo = word[1];
        return 1;
    }

    /*
     * On the PC there is no data memory at 0x02000000, so MEM32(address) is a
     * normal array (one entry per 32-bit word). On the CPU it is the real
     * data memory. Either way, MEM32(0x02000020) reads the same place.
     */
    static uint32_t pc_data_mem[128];
    #define MEM32(addr)  (pc_data_mem[((addr) - 0x02000000u) >> 2])

#else  // for the test device

    void _put_byte(char c) { }
    void _put_value(uint8_t val) { }
    void _put_hex(uint32_t val) { }
    void _put_str(char *str) { }

    #define MEM32(addr)  (*(volatile uint32_t *)(addr))

#endif

/*
Functions Usage

To print while debugging, use the functions below, not printf().
On the PC they print. On the CPU they are empty, so they cost nothing there
and the same file still builds with generatehex.sh.

for a character: _put_byte('A');                        (putchar() on the PC)
for newline:     _put_byte('\n');
for string:      _put_str("your string here");
for number:      _put_value(your_number_here);           0 to 255, then a newline
for 32 bits:     _put_hex(your_32_bit_value_here);       8 hex digits, then a newline

Start every debug line with "dbg:" and end it with a newline (_put_value
and _put_hex end the line for you). test.sh and the evaluator skip the
lines that start with "dbg:", so these prints can stay in the file you
submit. Any other line you print counts as part of your output (see
"Output (PC)" at the top) and makes it wrong.

Examples:
        _put_str("dbg: start_point = ");     _put_value(start_point);
        _put_str("dbg: end_point = ");       _put_value(end_point);
        _put_str("dbg: ENCRYPTED_HI = ");    _put_hex(ENCRYPTED_HI);    // encrypted block, bytes 0..3
        _put_str("dbg: ENCRYPTED_LO = ");    _put_hex(ENCRYPTED_LO);    // encrypted block, bytes 4..7
        _put_str("dbg: first character = "); _put_byte(message[0]); _put_byte('\n');
        _put_str("dbg: Hello World!\n");

*/

// Custom Functions

// ############# Add your code here #############
#pragma GCC optimize("Og")   // this and everything after it (incl. main) is built for few registers / small frames

// ---- planner: depth-first search over the arena, no distance table ----
// The arena has only two independent loops, so a node has very few simple paths
// to another node. The search keeps everything in registers and in the output
// array itself: path[] holds the route walked so far, and the two spare top bits
// of each entry remember which neighbour of that node is tried next.
// Pass 0 finds the cheapest cost, pass 1 stops at the first route with that cost.
// Node 36 hangs off node 1 by the wavy line only, so it is added in code.

// neighbours of node n (1..35): three fields of 10 bits, field = node | q << 6,
// line weight = 2 * q + 3 (5, 7, 11, 15, 19); 0 = no more neighbours.
// The order inside a word decides which of two equally short routes is used
// (4-1-5-7 / 4-14-15-7). Only constants and compares: no table in memory.
static inline __attribute__((always_inline)) uint32_t adj(uint8_t n) {
        if (n & 32) {
            if (n & 16) {
                return 0x00000000;
            }
            if (n & 8) {
                return 0x00000000;
            }
            if (n & 4) {
                return 0x00000000;
            }
            if (n & 2) {
                if (n & 1) {
                    return 0x00087E1E;
                }
                return 0x0000005F;
            }
            if (n & 1) {
                return 0x0000005E;
            }
            return 0x0006705D;
        }
        if (n & 16) {
            if (n & 8) {
                if (n & 4) {
                    if (n & 2) {
                        if (n & 1) {
                            return 0x2231885C;
                        }
                        return 0x2231860D;
                    }
                    if (n & 1) {
                        return 0x06046D1A;
                    }
                    return 0x00017DA0;
                }
                if (n & 2) {
                    if (n & 1) {
                        return 0x11D16114;
                    }
                    return 0x00047457;
                }
                if (n & 1) {
                    return 0x00025C56;
                }
                return 0x0000005B;
            }
            if (n & 4) {
                if (n & 2) {
                    if (n & 1) {
                        return 0x05A26490;
                    }
                    return 0x00000059;
                }
                if (n & 1) {
                    return 0x00000054;
                }
                return 0x11B15508;
            }
            if (n & 2) {
                if (n & 1) {
                    return 0x0001488B;
                }
                return 0x00000053;
            }
            if (n & 1) {
                return 0x00000050;
            }
            return 0x00025C51;
        }
        if (n & 8) {
            if (n & 4) {
                if (n & 2) {
                    if (n & 1) {
                        return 0x00013907;
                    }
                    return 0x04F13584;
                }
                if (n & 1) {
                    return 0x0008784E;
                }
                return 0x00000049;
            }
            if (n & 2) {
                if (n & 1) {
                    return 0x09322448;
                }
                return 0x00000047;
            }
            if (n & 1) {
                return 0x0001308B;
            }
            return 0x11412D05;
        }
        if (n & 4) {
            if (n & 2) {
                if (n & 1) {
                    return 0x04A4150F;
                }
                return 0x00010D81;
            }
            if (n & 1) {
                return 0x10841C41;
            }
            return 0x18E10981;
        }
        if (n & 2) {
            if (n & 1) {
                return 0x00000046;
            }
            return 0x00000044;
        }
        if (n & 1) {
            return 0x04561984;
        }
        return 0x00000000;
    return 0;
}

// returns the number of nodes written to path[] (0 = no route)
// The search is cost-bounded: routes dearer than lim are not walked, so it never
// goes much deeper than the real route (every path[] byte it touches costs RAM).
// Pass 0 raises lim in small steps until a route exists and keeps the cheapest cost.
// Pass 1 (lim = that cost) stops at the first route with exactly that cost.
static inline __attribute__((always_inline)) uint8_t plan_path(uint8_t *path, uint8_t s, uint8_t t) {
    if ((uint8_t)(s - 1) > 35 || (uint8_t)(t - 1) > 35) return 0;
    if (s == t) { path[0] = s; return 1; }
    // the wavy line to node 36 is only ever the first or the last step; it is
    // left out of the search and added at the end (t bit 7 = first, bit 6 = last)
    if (s == 36) { s = 1; t |= 128; }
    if (t == 36) { t = 1 | 64; }

    uint16_t best = 0x7FFF, cost = 0, lim = 8;          // bit 15 of best = pass 1
    uint8_t  n = 1;
    path[0] = s;
    for (;;) {
        uint8_t e = path[n - 1], p = e & 63, k = e >> 6;
        if (p == (t & 63)) {                            // reached the end node
            if (best & 0x8000) { if (cost == (best & 0x7FFF)) break; }  // the route is in path[0..n)
            else if (cost < best) best = cost;
            n--;                                        // back to the node before
        } else {
            uint32_t a = adj(p);
            if (k) {                                    // came back from neighbour k-1: take its weight off again
                for (uint8_t j = k; j > 1; j--) a >>= 10;       // (shifts only: no multiply on this CPU)
                cost -= 3 + 2 * ((a >> 6) & 15); a >>= 10;
            }
            while (k < 3) {                             // next neighbour that is not on the route yet and not too dear
                if (!(a & 63)) { k = 3; break; }
                uint8_t i = 0;
                while (i < n && (path[i] & 63) != (a & 63)) i++;
                if (i == n && (uint16_t)(cost + 3 + 2 * ((a >> 6) & 15)) <= lim) break;
                a >>= 10; k++;
            }
            if (k < 3) { cost += 3 + 2 * ((a >> 6) & 15); path[n - 1] = p | ((k + 1) << 6); path[n++] = a & 63; }
            else n--;                                   // no neighbour left: go back
        }
        if (n == 0) {                                   // pass finished
            if (best & 0x8000) return 0;
            if (best != 0x7FFF) { lim = best; best |= 0x8000; }       // route found: now pick the first cheapest one
            else if (lim > 1000) return 0;                            // cannot be reached
            else lim += (lim >> 2) + 1;                               // nothing yet: allow dearer routes
            n = 1; cost = 0; path[0] &= 63;
        }
    }
    for (uint8_t i = 0; i < n; i++) path[i] &= 63;      // drop the helper bits
    if (t & 64) path[n++] = 36;
    if (t & 128) {                                      // 36 goes in front
        for (uint8_t i = n; i > 0; i--) path[i] = path[i - 1];
        path[0] = 36; n++;
    }
    return n;
}

// forward and inverse PRESENT S-box: 16 nibbles packed into two constants (no tables in memory)
static inline __attribute__((always_inline)) uint8_t sbox(uint8_t x) {
    uint32_t w = (x & 8) ? 0x21748FE3 : 0xDA09B65C;
    return (w >> ((x & 7) << 2)) & 0xF;
}
static inline __attribute__((always_inline)) uint8_t inv_sbox(uint8_t x) {
    uint32_t w = (x & 8) ? 0xA970364B : 0xD21C8FE5;
    return (w >> ((x & 7) << 2)) & 0xF;
}

// PRESENT-80 decryption of the block hi:lo, returned as hi:lo. Registers only.
// The 80-bit key register is kh:km:kl = bits 79..48 : 47..16 : 15..0.
// The round key is the top 64 bits, kh:km.
static inline __attribute__((always_inline)) uint64_t present_decrypt(uint32_t hi, uint32_t lo) {
    uint32_t kh = PRESENT_KEY_HI, km = PRESENT_KEY_MID, kl = PRESENT_KEY_LO, x, y;
    uint8_t  i, j;
    for (i = 1; i <= 31; i++) {                          // key schedule forward: register now holds K32
        x = (kl >> 3) | ((km & 7) << 13);                // rotate left by 61 = rotate right by 19:
        y = (km >> 3) | ((kh & 7) << 29);                //   first right by 3 ...
        kh = (kh >> 3) | ((kl & 7) << 29);
        kl = y & 0xFFFF;                                 //   ... then right by 16
        km = (kh << 16) | (y >> 16);
        kh = (x << 16) | (kh >> 16);
        kh = (kh & 0x0FFFFFFF) | ((uint32_t)sbox(kh >> 28) << 28);
        km ^= i >> 1;                                    // counter bits 4..1 -> key bits 19..16
        kl ^= (uint32_t)(i & 1) << 15;                   // counter bit 0   -> key bit 15
    }
    hi ^= kh; lo ^= km;
    for (i = 31; i >= 1; i--) {
        // inverse P layer + inverse S-box, one nibble at a time:
        // new nibble j = bits j, 16+j, 32+j, 48+j of the old block (bit 0 first)
        uint32_t nl = 0, nh = 0;                         // the result is shifted in from the top
        for (j = 0; j < 16; j++) {
            uint8_t v = inv_sbox((lo & 1) | ((lo >> 15) & 2) | ((hi & 1) << 2) | ((hi >> 13) & 8));
            lo >>= 1; hi >>= 1;
            nl = (nl >> 4) | (nh << 28);
            nh = (nh >> 4) | ((uint32_t)v << 28);
        }
        hi = nh; lo = nl;
        // key schedule backward: register now holds K_i
        km ^= i >> 1;
        kl ^= (uint32_t)(i & 1) << 15;
        kh = (kh & 0x0FFFFFFF) | ((uint32_t)inv_sbox(kh >> 28) << 28);
        x = kh; y = km;                                  // rotate left by 19: first by 16 ...
        kh = (kh << 16) | (km >> 16);
        km = (y << 16) | kl;
        kl = x >> 16;
        x = (kh << 3) | (km >> 29);                      // ... then by 3
        y = (km << 3) | (kl >> 13);
        kl = ((kl << 3) & 0xFFFF) | (kh >> 29);
        kh = x; km = y;
        hi ^= kh; lo ^= km;
    }
    return ((uint64_t)hi << 32) | lo;
}

// add your own #defines and functions here
// (e.g. the PRESENT-80 decryption and the path planner)

// ##############################################

// main function
int main(int argc, char const *argv[]) {

    #ifdef __linux__

        if (argc < 4) {
            _put_str("usage: ./Path_Planner_Dec <current_node> <next_node> <is_encrypted>\n");
            _put_str("       current_node     : where the bot is, e.g. 35 (the start box)\n");
            _put_str("       is_encrypted = 0 : next_node is a node number, e.g. 7\n");
            _put_str("       is_encrypted = 1 : next_node is the encrypted code, 16 hex digits\n");
            return 1;
        }
        uint8_t  CURRENT_NODE        = atoi(argv[1]);
        uint8_t  IS_ENCRYPTED        = atoi(argv[3]);
        uint8_t  NEXT_NODE           = 0;
        uint32_t ENCRYPTED_HI        = 0;
        uint32_t ENCRYPTED_LO        = 0;
        if (IS_ENCRYPTED) {
            if (!read_block(argv[2], &ENCRYPTED_HI, &ENCRYPTED_LO)) {
                _put_str("with is_encrypted = 1, next_node must be exactly 16 hex digits\n");
                return 1;
            }
        }
        else {
            NEXT_NODE = atoi(argv[2]);
        }
        uint8_t MESSAGE_0           = 0;
        uint8_t MESSAGE_1           = 0;
        uint8_t MESSAGE_2           = 0;
        uint8_t MESSAGE_3           = 0;
        uint8_t MESSAGE_4           = 0;
        uint8_t NODE_POINT          = 0;
        uint8_t CPU_DONE            = 0;

    #else
        // Address value of variables are updated for RISC-V Implementation
        // inputs: 0x02000000 .. 0x0200000F
        #define ENCRYPTED_HI        (* (volatile uint32_t * ) 0x02000000)
        #define ENCRYPTED_LO        (* (volatile uint32_t * ) 0x02000004)
        #define IS_ENCRYPTED        (* (volatile uint8_t  * ) 0x02000008)
        #define NEXT_NODE           (* (volatile uint8_t  * ) 0x0200000c)
        #define CURRENT_NODE        (* (volatile uint8_t  * ) 0x0200000d)
        // outputs: 0x02000010 .. 0x0200001F
        #define MESSAGE_0           (* (volatile uint8_t  * ) 0x02000010)
        #define MESSAGE_1           (* (volatile uint8_t  * ) 0x02000011)
        #define MESSAGE_2           (* (volatile uint8_t  * ) 0x02000012)
        #define MESSAGE_3           (* (volatile uint8_t  * ) 0x02000013)
        #define MESSAGE_4           (* (volatile uint8_t  * ) 0x02000014)
        #define NODE_POINT          (* (volatile uint8_t  * ) 0x02000018)
        #define CPU_DONE            (* (volatile uint8_t  * ) 0x0200001c)

    #endif

    // read once here: for the next run, the program may write IS_ENCRYPTED = 0
    uint8_t is_encrypted = IS_ENCRYPTED;

    // the message: bytes 1..5 of the decrypted block (0x00 = no character)
    uint8_t message[5] = { 0, 0, 0, 0, 0 };

    // array to store the planned path
    uint8_t path_planned[40];
    // index to keep track of the path_planned array
    uint8_t idx = 0;

    uint8_t start_point = CURRENT_NODE;   // where the bot is
    uint8_t end_point   = 0;              // where the bot goes

    // ############# Add your code here #############

    // set path_planned[] and idx, message[] when is_encrypted = 1, and the
    // inputs for the next run (see Outputs at the top of this file)

    // no working buffers: the planner and the decryption keep their state in
    // registers and in path_planned[] itself

    if (is_encrypted) {
        uint64_t r = present_decrypt(ENCRYPTED_HI, ENCRYPTED_LO);
        uint32_t hi = r >> 32, lo = (uint32_t) r;
        volatile uint8_t *m = message;           // keep the 5 bytes in memory, not in saved registers
        m[0] = hi >> 16;                         // bytes 1..5
        m[1] = hi >> 8;
        m[2] = hi;
        m[3] = lo >> 24;
        m[4] = lo >> 16;
        end_point = lo;                          // byte 7: drop node
        start_point = CURRENT_NODE;              // read again here, so it need not be kept during the decryption
        if (!(hi >> 24)) {                       // done flag (byte 0) = 0: inputs for the next move
            IS_ENCRYPTED = 0;
            CURRENT_NODE = end_point;
            NEXT_NODE    = lo >> 8;              // byte 6: next pick-up node
        }
    } else {
        end_point = NEXT_NODE;
    }

    idx = plan_path(path_planned, start_point, end_point);

    // ##############################################

    // the message bytes are written into data memory (encrypted block only).
    if (is_encrypted) {
        MESSAGE_0 = message[0];
        MESSAGE_1 = message[1];
        MESSAGE_2 = message[2];
        MESSAGE_3 = message[3];
        MESSAGE_4 = message[4];
    }
    // the node values are written into data memory sequentially.
    for (int i = 0; i < idx; ++i) {
        NODE_POINT = path_planned[i];
    }
    // Path Planning Computation Done Flag
    CPU_DONE = 1;

    #ifdef __linux__    // for host pc: the output test.sh reads (see "Output (PC)" at the top)

        if (is_encrypted) {
            _put_str("Message : ");
            for (int i = 0; i < 5; ++i) {
                if (message[i]) _put_byte(message[i]);
            }
            _put_byte('\n');
        }
        for (int i = 0; i < idx; ++i) {
            _put_value(path_planned[i]);
        }
        if (is_encrypted) {
            if (IS_ENCRYPTED == 0) {            // the inputs written for the next run
                _put_str("Next current_node : ");
                _put_value(CURRENT_NODE);
                _put_str("Next next_node : ");
                _put_value(NEXT_NODE);
            }
            else {
                _put_str("Done\n");
            }
        }

    #endif

    return 0;
}