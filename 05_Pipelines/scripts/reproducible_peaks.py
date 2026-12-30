#!/usr/bin/env python3
r"""Select reproducible peaks from biological replicates of one condition.

Examples (run from the scripts directory):
  python3 reproducible_peaks.py pair rep1.bed rep2.bed -o intersections.bed
  python3 reproducible_peaks.py coverage rep*.bed -k 2 -o supported.bed
  python3 reproducible_peaks.py pooled rep*.bed --pooled calls.bed -o pooled_supported.bed
  python3 reproducible_peaks.py summit rep*.narrowPeak --chrom-sizes hg38.sizes \
      --blacklist blacklist.bed --width 500 --min-spm 3 -o summits.tsv
  bash reproducible_peaks_idr.sh -u pooled.narrowPeak -o idr.narrowPeak \
      rep1.narrowPeak rep2.narrowPeak

Requires Python 3.8+ (standard library). Inputs may be gzip compressed (.gz).
Supply one independently called peak file per biological replicate, all on the
same assembly. All methods ignore strand and use BED half-open coordinates.
An optional blacklist excludes entire overlapping input intervals (summit
windows for summit mode). Output is plain text in chromosome/coordinate order.
An empty result is a valid empty file. See each subcommand's --help for details.

Use pair for reciprocal overlap of individual calls, coverage for shared bases,
pooled to preserve pooled call boundaries, and summit for representative loci.
Use the adjacent IDR script for a rank-based model on two narrowPeak files.
MSPC and ChIP-R are separate statistical workflows described in the methods note.
"""

import argparse
import gzip
import math
import sys
from bisect import bisect_right
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import groupby
from pathlib import Path
from tempfile import NamedTemporaryFile
from typing import NamedTuple


class Peak(NamedTuple):
    chrom: str
    start: int
    end: int
    fields: tuple


def rows(path):
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt") as stream:
        for line_number, line in enumerate(stream, 1):
            fields = line.split()
            if fields and not fields[0].startswith("#") and fields[0] not in ("track", "browser"):
                yield line_number, fields


def read_peaks(path):
    for number, fields in rows(path):
        try:
            chrom, start_text, end_text = fields[:3]
            start, end = int(start_text), int(end_text)
            if not 0 <= start < end:
                raise ValueError
        except ValueError:
            raise ValueError(f"{path}:{number}: expected a nonempty BED interval") from None
        yield Peak(chrom, start, end, tuple(fields))


def union_by_chrom(peaks):
    intervals = defaultdict(list)
    for chrom, start, end, _ in sorted(peaks):
        merged = intervals[chrom]
        if merged and start <= merged[-1][1]:
            merged[-1] = (merged[-1][0], max(end, merged[-1][1]))
        else:
            merged.append((start, end))
    return intervals


class CoverageIndex:
    """Cumulative union length allows two binary searches per coverage query."""

    def __init__(self, peaks):
        self.chromosomes = {}
        for chrom, intervals in union_by_chrom(peaks).items():
            starts, ends = zip(*intervals)
            cumulative = [0]
            for start, end in intervals:
                cumulative.append(cumulative[-1] + end - start)
            self.chromosomes[chrom] = starts, ends, cumulative

    def covered(self, chrom, start, end):
        if chrom not in self.chromosomes:
            return 0
        starts, ends, cumulative = self.chromosomes[chrom]

        def bases_before(position):
            count = bisect_right(starts, position)
            if count == 0:
                return 0
            return cumulative[count] - max(0, ends[count - 1] - position)

        return bases_before(end) - bases_before(start)


def reciprocal_hits(left, right, fraction):
    # Expire intervals at their end before processing starts at that coordinate.
    events = []
    for side, peaks in enumerate((left, right)):
        for index, peak in enumerate(peaks):
            events.append((peak.chrom, peak.start, 1, side, index))
            events.append((peak.chrom, peak.end, 0, side, index))
    active = [{}, {}]
    for _, _, opening, side, index in sorted(events):
        if not opening:
            del active[side][index]
            continue
        peak = (left, right)[side][index]
        for other_index, other in active[1 - side].items():
            overlap = min(peak.end, other.end) - max(peak.start, other.start)
            length = max(peak.end - peak.start, other.end - other.start)
            if overlap * fraction.denominator >= length * fraction.numerator:
                yield (other_index, index) if side else (index, other_index)
        active[side][index] = peak


def pair_intersections(samples, fraction):
    left, right = samples
    # Emit each distinct intersection once; keep overlapping intersections separate.
    return sorted({
        (left[i].chrom, max(left[i].start, right[j].start), min(left[i].end, right[j].end))
        for i, j in reciprocal_hits(left, right, fraction)
    })


def supported_segments(samples, minimum):
    events = defaultdict(Counter)
    for peaks in samples:
        # Union each replicate first so nested calls cast only one vote per base.
        for chrom, intervals in union_by_chrom(peaks).items():
            for start, end in intervals:
                events[chrom][start] += 1
                events[chrom][end] -= 1
    for chrom, changes in sorted(events.items()):
        support = 0
        for position, change in sorted(changes.items()):
            previous = support
            support += change
            if previous < minimum <= support:
                start = position
            elif support < minimum <= previous:
                yield chrom, start, position


def pooled_peaks(samples, candidates, fraction, minimum):
    indices = [CoverageIndex(peaks) for peaks in samples]
    for peak in sorted(candidates):
        required = (peak.end - peak.start) * fraction.numerator
        votes = sum(index.covered(*peak[:3]) * fraction.denominator >= required for index in indices)
        if votes >= minimum:
            yield peak.fields


def best_in_clusters(peaks):
    # Match BEDTools cluster semantics, including touching and transitive intervals.
    for _, group in groupby(sorted(peaks), key=lambda peak: peak.chrom):
        best = None
        for peak in group:
            if best is None or peak.start > cluster_end:
                if best is not None:
                    yield best
                best, cluster_end = peak, peak.end
            else:
                cluster_end = max(cluster_end, peak.end)
                if peak.fields[0] > best.fields[0]:
                    best = peak
        if best is not None:
            yield best


def summit_windows(path, sizes, blacklist, width, minimum_spm):
    windows = []
    for peak in read_peaks(path):
        try:
            score = float(peak.fields[7])
            offset = int(peak.fields[9])
            length = sizes[peak.chrom]
            if peak.end > length or not math.isfinite(score) or score < -1:
                raise ValueError
            if offset == -1 or score == -1:
                continue
            if not 0 <= offset < peak.end - peak.start or score < 0:
                raise ValueError
        except (IndexError, KeyError, ValueError):
            raise ValueError(f"{path}: invalid narrowPeak or chromosome size at {peak[:3]}") from None
        start = peak.start + offset - width // 2
        end = start + width
        if start >= 0 and end <= length and not blacklist.covered(peak.chrom, start, end):
            windows.append(Peak(peak.chrom, start, end, (score, peak.fields[3])))
    selected = list(best_in_clusters(windows))
    total = sum(peak.fields[0] for peak in selected)
    if total:
        for peak in selected:
            spm = peak.fields[0] / total * 1_000_000
            if spm >= minimum_spm:
                yield peak._replace(fields=(spm, peak.fields[1]))


def summit_consensus(args, blacklist):
    sizes = {}
    for number, fields in rows(args.chrom_sizes):
        if len(fields) < 2 or fields[0] in sizes or int(fields[1]) <= 0:
            raise ValueError(f"{args.chrom_sizes}:{number}: invalid chromosome size")
        sizes[fields[0]] = int(fields[1])
    samples = [list(summit_windows(path, sizes, blacklist, args.width, args.min_spm))
               for path in args.replicates]
    votes = [[1] * len(peaks) for peaks in samples]
    for i, left in enumerate(samples):
        for j in range(i + 1, len(samples)):
            left_hits, right_hits = set(), set()
            for left_index, right_index in reciprocal_hits(left, samples[j], args.fraction):
                left_hits.add(left_index)
                right_hits.add(right_index)
            for index in left_hits:
                votes[i][index] += 1
            for index in right_hits:
                votes[j][index] += 1
    supported = (peak for peaks, counts in zip(samples, votes)
                 for peak, count in zip(peaks, counts) if count >= args.min_replicates)
    for peak in best_in_clusters(supported):
        spm, name = peak.fields
        yield (*peak[:3], name, format(spm, ".12g"))


def overlap_fraction(value):
    try:
        fraction = Fraction(value)
    except (ValueError, ZeroDivisionError):
        raise argparse.ArgumentTypeError("expected a fraction in (0, 1]") from None
    if not 0 < fraction <= 1:
        raise argparse.ArgumentTypeError("expected a fraction in (0, 1]")
    return fraction


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    methods = parser.add_subparsers(dest="method", required=True)
    descriptions = {
        "pair": "Two replicates. Write distinct reciprocal-overlap intersections as BED3.",
        "coverage": "Write merged BED3 segments covered by at least K distinct replicates.",
        "pooled": "Retain all columns of pooled calls covered sufficiently in at least K replicates.",
        "summit": ("Center exact-width windows on narrowPeak summits. Skip missing summit/p-value "
                   "(-1) and windows crossing chromosome ends. Keep the highest column-8 score per "
                   "connected cluster within each replicate, normalize to SPM, then filter by SPM "
                   "and reciprocal replicate support (including self). Keep the highest SPM per "
                   "final cluster; ties prefer leftmost coordinates then name. Write headerless TSV "
                   "columns chrom, start, end, source name, SPM."),
    }
    for name, description in descriptions.items():
        sub = methods.add_parser(name, help=description.split(".")[0], description=description)
        sub.add_argument("replicates", nargs="+", type=Path, help="one peak file per biological replicate")
        sub.add_argument("-o", "--output", required=True, type=Path, help="destination file")
        sub.add_argument("--blacklist", type=Path, help="exclude intervals overlapping this BED file")
        if name != "pair":
            sub.add_argument("-k", "--min-replicates", type=int, default=2, help="required replicates (default 2)")
        if name != "coverage":
            metric = "pooled interval covered by the replicate union" if name == "pooled" else "each interval covered by its partner"
            sub.add_argument("-f", "--fraction", type=overlap_fraction, default=Fraction(1, 2),
                             help=f"minimum fraction of {metric} (default 0.5)")
        if name == "pooled":
            sub.add_argument("--pooled", type=Path, required=True, help="peaks called on pooled reads")
        if name == "summit":
            sub.add_argument("--chrom-sizes", required=True, type=Path, help="chromosome names and lengths")
            sub.add_argument("--width", type=int, default=500, help="summit window width in bp (default 500)")
            sub.add_argument("--min-spm", type=float, default=3, help="minimum score per million (default 3)")
    args = parser.parse_args()
    n = len(args.replicates)
    if n < 2 or (args.method == "pair" and n != 2):
        parser.error("pair requires exactly two replicates; other methods require at least two")
    if not 1 <= getattr(args, "min_replicates", 2) <= n:
        parser.error("minimum replicate count must be between 1 and the number of replicates")
    if args.method == "summit" and (args.width < 1 or not 0 <= args.min_spm < math.inf):
        parser.error("width must be positive and minimum SPM finite and nonnegative")
    return args


def main():
    args = parse_args()
    inputs = [path for key, path in vars(args).items() if isinstance(path, Path) and key != "output"]
    input_stats = (path.stat() for path in args.replicates + inputs)
    identities = {(info.st_dev, info.st_ino) for info in input_stats}
    if len(identities) != len(args.replicates) + len(inputs):
        raise ValueError("each input must refer to a distinct file")
    if args.output.exists() and (args.output.stat().st_dev, args.output.stat().st_ino) in identities:
        raise ValueError("output would overwrite an input file")

    blacklist = CoverageIndex(read_peaks(args.blacklist) if args.blacklist else [])

    def filtered(path):
        return [peak for peak in read_peaks(path) if not blacklist.covered(*peak[:3])]

    if args.method == "summit":
        result = summit_consensus(args, blacklist)
    else:
        samples = [filtered(path) for path in args.replicates]
        if args.method == "pair":
            result = pair_intersections(samples, args.fraction)
        elif args.method == "coverage":
            result = supported_segments(samples, args.min_replicates)
        else:
            result = pooled_peaks(samples, filtered(args.pooled), args.fraction, args.min_replicates)

    # Publish only after every input and output row has been processed successfully.
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile("w", dir=args.output.parent, delete=False) as stream:
        temporary = Path(stream.name)
        try:
            for row in result:
                print(*row, sep="\t", file=stream)
            stream.close()
            temporary.replace(args.output)
        finally:
            temporary.unlink(missing_ok=True)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, EOFError) as error:
        sys.exit(f"Error: {error}")
