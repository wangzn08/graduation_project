import assert from 'node:assert/strict';

const words = 139;
const banks = 8;
const retireLead = 18;
const responseDelay = 3;
const stride = 153;

// Only base word and diagonal affect ring occupancy. Fine shift affects
// data but does not change request, contribution or retirement cycles.
function trace(base, diagonal) {
    const first = (base - diagonal) & 7;
    let cycle = first;
    let logicalWord = base;
    let count = 0;
    let tail = base === words - 1;
    let gap = 0;
    let read = true;
    let synthetic = false;
    const contributions = [];
    for (;;) {
        if (count && ((read && !tail) || synthetic)) {
            const address = count - 1;
            const commit = cycle + responseDelay;
            assert(commit < retireLead + address);
            contributions.push(commit);
        }
        if (synthetic || (read && !tail && count === words)) break;
        if (!read) {
            read = gap <= 1;
            gap = Math.max(0, gap - 1);
        } else if (tail) {
            read = false;
            tail = false;
            gap = 5;
        } else {
            count++;
            const word = logicalWord++;
            if (word === words - 2) tail = true;
            else if (word >= 2 * (words - 1)) {
                read = false;
                synthetic = true;
            }
        }
        cycle++;
    }
    assert.equal(contributions.length, words);
    return { first, last: cycle, firstCommit: contributions[0],
        lastCommit: contributions.at(-1) };
}

const traces = Array.from({ length: banks }, (_, diagonal) =>
    Array.from({ length: words }, (_, base) => trace(base, diagonal)));

function collisions(period) {
    let count = 0;
    for (let diagonal = 0; diagonal < banks; diagonal++) {
        const nextDiagonal = (diagonal + period) & 7;
        for (const previous of traces[diagonal]) {
            for (const next of traces[nextDiagonal]) {
                if (period + next.first <= previous.last) count++;
            }
        }
    }
    return count;
}

const oldLastRetire = retireLead + words - 1;
const all = traces.flat();
const lastToken = Math.max(...all.map(({ last }) => last));
const lastCommit = Math.max(...all.map((t) => t.lastCommit));
const firstNextCommit = stride + Math.min(...all.map((t) => t.firstCommit));
const nominalCollisions = collisions(144);
assert(nominalCollisions > 0);
for (let period = 144; period < stride; period++) assert(collisions(period) > 0);
assert.equal(collisions(stride), 0);
assert(lastCommit < oldLastRetire && oldLastRetire < firstNextCommit);
assert(oldLastRetire + 1 < stride + retireLead);
console.log({ nominalCollisions, stride, lastToken, lastCommit,
    oldLastRetire, firstNextCommit });
