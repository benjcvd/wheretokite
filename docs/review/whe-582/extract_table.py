import os
import sys

sys.path.append(os.path.expanduser("~/Library/Python/3.9/lib/python/site-packages"))
import pypdf
from multiprocessing import Pool

PDF = "/tmp/whe582/dl/t2026.pdf"
N = 4


def part(k):
    r = pypdf.PdfReader(PDF)
    out = []
    for i in range(k, len(r.pages), N):
        try:
            t = r.pages[i].extract_text() or ""
        except Exception as e:
            t = "ERR %r" % e
        out.append((i, t))
    return out


if __name__ == "__main__":
    with Pool(N) as p:
        pages = sorted(x for l in p.map(part, range(N)) for x in l)
    with open("/tmp/whe582/t2026.txt", "w") as f:
        for i, t in pages:
            f.write("\n=====PAGE %d\n%s" % (i + 1, t))
    print(len(pages), sum(len(t) for _, t in pages))
