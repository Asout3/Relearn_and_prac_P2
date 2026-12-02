#!/usr/bin/env python3
"""Reference integer square root: floor(sqrt(y)), exact, no floats."""

import sys
import math


def main() -> None:
    y = int(sys.argv[1], 0)      # parse decimal ("144") or hex ("0x90")
    result = math.isqrt(y)       # exact floor(sqrt(y))
    sys.stdout.write(str(result))  # NO trailing newline


if __name__ == "__main__":
    main()