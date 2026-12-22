"""Extract the Pearson series from Requena and Reher (2023), Figure 3.
Usage: python requena.py /path/to/article.pdf
"""
import sys

import fitz
import numpy as np

# The publisher PDF stores the line as a vector outline. Use its centre at
# each cohort position and calibrate against axis marks spaced by 0.02.
with fitz.open(sys.argv[1]) as doc:
    g = doc[5].get_drawings()
points = np.array([[item[1].x, item[1].y] for item in g[3]["items"]])
ticks = np.array([item[1].x0 + item[1].width / 2 for item in g[2]["items"]])
heights = [item[1].y0 + item[1].height / 2 for item in g[1]["items"] + g[0]["items"]]
scale = np.polyfit(heights, np.arange(10) * 0.02, 1)
assert len(ticks) == 10
for x in (ticks[1:] + ticks[:-1]) / 2:
    y = points[abs(points[:, 0] - x) < 1, 1]
    print(f"{np.polyval(scale, (max(y) + min(y)) / 2):.3f}")
