#!/usr/bin/env python3
"""Python adaptation of the Typst solution (shelters / lake puzzle).

The A* search runs on `heapq` from the Python standard library: no
external dependency at all. The search is lazy (states are generated
only when expanded), which is also what keeps part 2 cheap.

Structure mirrors the Typst file:
  read-shelter / read-region / read-lake -> parsing into node graphs
  shelter-a-star / region-a-star         -> A* searches
  part1 / part2                          -> the two answers

The A* interface matches the Typst one: nodes are integer ids, every
edge has cost 1, and each neighbour carries its own heuristic value
(Manhattan distance to the goal in part 1, BFS distance in part 2).
"""

import re
from collections import deque
from heapq import heappop, heappush
from math import prod

INPUT = """###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
"""

INFINITY = 10**9


# ------------------------------------------------------------------ helpers

def transpose(a):
    """array.zip(..a): rows -> columns."""
    return [list(col) for col in zip(*a)]


def manhattan(a, b):
    return abs(a["x"] - b["x"]) + abs(a["y"] - b["y"])


def parse_grid(text):
    return [list(line) for line in text.splitlines() if line]


# ------------------------------------------------------------------ parsing

def read_shelter(cols):
    """cols: list of columns -> shelter dict (mirrors read-shelter)."""
    sep = ["#"] * len(cols[0])            # full '#' columns around the grid
    grid = [sep, *cols, sep]
    rows = transpose(grid)                # work on rows

    ids = []                              # per-cell node id, -1 == wall
    nodes_data = []
    cid = 0
    for y, row in enumerate(rows):
        row_ids = []
        for x, cell in enumerate(row):
            if cell == "#":
                row_ids.append(-1)
                continue
            nodes_data.append({"id": cid, "x": x, "y": y, "cell": cell})
            row_ids.append(cid)
            cid += 1
        ids.append(row_ids)

    begin = next(n for n in nodes_data if n["cell"] == "@")
    end = next(n for n in nodes_data if n["cell"] == "S")

    nodes = []
    for row_ids in ids:
        for nid in row_ids:
            if nid == -1:
                continue
            node = nodes_data[nid]
            x, y = node["x"], node["y"]
            neighbors = [                    # up, down, left, right
                ids[y - 1][x],
                ids[y + 1][x],
                row_ids[x - 1],
                row_ids[x + 1],
            ]
            nodes.append({
                "x": x,
                "y": y,
                "neighbors": neighbors,
                "score": manhattan(node, end),   # h(node)
            })

    return {
        "width": len(rows[0]),
        "height": len(rows),
        "begin": (begin["id"], manhattan(begin, end)),
        "end": end["id"],
        "ids": ids,
        "nodes": nodes,
    }


def read_region(text):
    """Split the columns into shelters, separated by uniform columns."""
    shelters, current = [], []
    for col in transpose(parse_grid(text)):
        if len(set(col)) == 1:              # uniform column == separator
            if current:
                shelters.append(current)
                current = []
        else:
            current.append(col)
    if current:
        shelters.append(current)
    return [read_shelter(s) for s in shelters]


def read_lake(text):
    return [read_region(t) for t in re.split(r"\r?\n\r?\n", text.strip()) if t]


# ------------------------------------------------------------------ A* engine

def a_star(begin, neighbors, end):
    """A* over a lazily generated graph, mirroring a-star.typ.

    begin:    (start id, h(start))
    neighbors: u -> iterable of (v, h(v)) successor pairs (edge cost is 1)
    end:      goal node id

    Returns the list of node ids from begin to end, inclusive.
    Straight lazy A* on the stdlib heapq: states are generated only when
    they are expanded, so unreachable parts of the state space are never
    touched (no graph materialisation needed).
    """
    g_score = {begin[0]: 0}
    parent = {begin[0]: None}
    pending = [(begin[1], 0, begin[0])]     # (f, g, node)
    done = set()
    while pending:
        _, g, u = heappop(pending)
        if u == end:
            path = []
            while u is not None:
                path.append(u)
                u = parent[u]
            path.reverse()
            return path
        if u in done:
            continue
        done.add(u)
        for v, h in neighbors(u):
            ng = g + 1
            if ng < g_score.get(v, INFINITY):
                g_score[v] = ng
                parent[v] = u
                heappush(pending, (ng + h, ng, v))
    raise ValueError(f"no path to node {end}")


# ------------------------------------------------------------------ part 1

def shelter_a_star(shelter):
    nodes = shelter["nodes"]
    return a_star(
        shelter["begin"],
        lambda i: [(v, nodes[v]["score"])
                   for v in nodes[i]["neighbors"] if v != -1],
        shelter["end"],
    )


def distance_to_shelter(shelter):
    return len(shelter_a_star(shelter)) - 1


def distance_to_region(region):
    return sum(distance_to_shelter(s) for s in region)


def part1(text):
    result = 1
    for region in read_lake(text):
        result *= distance_to_region(region)
    return result


# ------------------------------------------------------------------ part 2

def shelter_data(shelter):
    """BFS distances from the exit + per-direction (cell, score) neighbours."""
    size = len(shelter["nodes"])
    scores = [INFINITY] * size
    scores[shelter["end"]] = 0
    queue = deque([shelter["end"]])
    while queue:
        u = queue.popleft()
        for v in shelter["nodes"][u]["neighbors"]:
            if v != -1 and scores[v] == INFINITY:
                scores[v] = scores[u] + 1
                queue.append(v)

    neighbors = []
    for idx, node in enumerate(shelter["nodes"]):
        row = []
        for n in node["neighbors"]:
            k = idx if n == -1 else n            # blocked robot stays put
            row.append((k, scores[k]))
        neighbors.append(row)

    begin_id = shelter["begin"][0]
    return {
        "size": size,
        "scores": scores,
        "neighbors": neighbors,
        "begin": (begin_id, scores[begin_id]),
    }


def indexes_at(k, sizes):
    """Mixed-radix decomposition: k -> digits (first size is most significant)."""
    ds, rem = [], k
    for s in reversed(sizes):
        ds.append(rem % s)
        rem //= s
    ds.reverse()
    return ds


def index_of(ds, sizes):
    """Inverse of indexes_at: digits -> k."""
    k = 0
    for d, s in zip(ds, sizes):
        k = k * s + d
    return k


def fusion(sizes, xs):
    """Combine one (cell, score) per robot into (state, max score)."""
    return index_of([x[0] for x in xs], sizes), max(x[1] for x in xs)


def dict_of_arrays(list_of_dicts):
    """Mirrors dict-of-arrays: [{k: v}] -> {k: [v]}."""
    if not list_of_dicts:
        return {}
    return {key: [d[key] for d in list_of_dicts]
            for key in list_of_dicts[0]}


def r_neighbor(rsd, idx):
    """Successors of a combined state: every robot moves in the same
    direction; a robot blocked by a wall stays on its cell."""
    current_robots = indexes_at(idx, rsd["size"])
    by_robot_by_direction = [
        rsd["neighbors"][s][current_robots[s]]
        for s in range(len(rsd["size"]))
    ]
    by_direction_by_robot = transpose(by_robot_by_direction)
    out, seen = [], set()
    for direction in by_direction_by_robot:
        state = fusion(rsd["size"], direction)
        if state[0] != idx and state[0] not in seen:
            seen.add(state[0])
            out.append(state)
    return out


def region_a_star(region):
    rsd = dict_of_arrays([shelter_data(s) for s in region])
    end = index_of([s["end"] for s in region], rsd["size"])
    return a_star(
        fusion(rsd["size"], rsd["begin"]),
        lambda idx: r_neighbor(rsd, idx),
        end,
    )


def broadcast_distance_to_region(region):
    return len(region_a_star(region)) - 1


def part2(text):
    result = 1
    for region in read_lake(text):
        result *= broadcast_distance_to_region(region)
    return result

def run(input_text):
    import time
    t0 = time.perf_counter()
    p1 = part1(input_text)
    t1 = time.perf_counter()
    p2 = part2(input_text)
    t2 = time.perf_counter()
    print(f"part 1: {p1}  ({t1 - t0:.2f}s)")
    print(f"part 2: {p2}  ({t2 - t1:.2f}s)")
    lake = read_lake(input_text)
    for i, region in enumerate(lake):
      print(f"part 2 / region {i}: {broadcast_distance_to_region(region)}")

if __name__ == "__main__":

    print("======== EXAMPLE ========")
    run(INPUT)
    print("======== ACTUAL INPUT ========")
    from pathlib import Path
    text = Path("input.txt").read_text(encoding="utf-8")
    run(text)



