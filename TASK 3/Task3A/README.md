# Task 3A: Path planner with decryption

`code/c_programs/Path_Planner_Dec.c` finds the shortest path between nodes of the arena (N1 to N36). When the input is an encrypted block, it decrypts it first.

## Arena weights

| Edge | Weight |
|---|---|
| Straight line | 5 |
| Ring arcs, inner to outer | 7, 11, 15, 19 |
| Wavy line N1 to N36 | 100 |

## Method

- **Path search:** depth-first search with a cost limit that grows until a route is found. It needs no large buffers and no multiply instruction.
- **Decryption:** PRESENT-80 (64-bit block, 80-bit key, 31 rounds), done in registers without lookup tables in memory.

The decrypted 8 bytes are: done flag, 5 message characters, next pick-up node, drop node.

## Scripts (run from `code/c_programs`)

```sh
bash c_simulator.sh -f Path_Planner_Dec.c -c 35 -n 7 -e 0   # one move, N35 to N7
bash test.sh                                                # fixed test moves
bash generatehex.sh                                         # build program.hex for the CPU
```
