#!/usr/bin/env python3
"""A bad internet connection in a box, for tests/party.sh --lag: passes UDP along late, and loses some.
lag.py LISTEN_PORT TARGET_PORT [one-way ms] [jitter ms] [loss %]"""
import heapq, random, select, socket, sys, time
listen, target = int(sys.argv[1]), int(sys.argv[2])
delay, jitter, loss = (float(v) for v in (sys.argv[3:6] + ["60", "20", "3"][len(sys.argv) - 3:]))
front = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
front.bind(("127.0.0.1", listen))
backs, late, n = {}, [], 0
while True:
    wait = max(0, late[0][0] - time.time()) if late else 1
    for s in select.select([front, *backs], [], [], wait)[0]:
        try: data, who = s.recvfrom(65535)
        except ConnectionError: continue
        if s is front:
            back = next((b for b, a in backs.items() if a == who), None)
            if back is None:
                back = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
                back.bind(("127.0.0.1", 0))
                backs[back] = who
            out = (back, ("127.0.0.1", target))
        else: out = (front, backs[s])
        if random.random() * 100 < loss: continue
        n += 1
        heapq.heappush(late, (time.time() + (delay + random.uniform(-jitter, jitter)) / 1000, n, data, out))
    while late and late[0][0] <= time.time():
        _, _, data, (s, to) = heapq.heappop(late)
        s.sendto(data, to)
