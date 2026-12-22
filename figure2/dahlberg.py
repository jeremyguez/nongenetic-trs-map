"""Digitize the dotted lines in Dahlberg (2013), pp. 239–240.
Usage: python dahlberg.py /path/to/29-9.pdf
Requires PyMuPDF, Pillow, scipy, numpy.
"""
import sys, io, csv
from pathlib import Path
import fitz
import numpy as np
from PIL import Image
from scipy import ndimage

source = 'https://doi.org/10.4054/DemRes.2013.29.9'
out = Path(__file__).resolve().parent
doc = fitz.open(sys.argv[1])
rows = []
for fig, pair, age, n, shape, tick_y, y_top, y_bottom in [
        (1,'Father–son',50,13,(574,959),446,350,390),
        (2,'Mother–daughter',45,19,(601,968),481,339,390)]:
    page = doc[7+fig]
    xref, = [img[0] for img in page.get_images()]
    a = np.array(Image.open(io.BytesIO(doc.extract_image(xref)['image'])).convert('L'))
    assert a.shape == shape
    # Labels at 1940, 1945, ... are centered BETWEEN consecutive tick marks.
    xt = np.where(a[tick_y,:] < 240)[0]
    xt = xt[xt>35]
    yt = np.where(a[:tick_y,38]<240)[0]
    assert len(xt)==25 and len(yt)==5
    x = np.polyval(np.polyfit(np.arange(len(xt))-.5,xt,1),np.arange(n))
    y_to_r = np.polyfit(yt,np.arange(4,-1,-1)/10,1)
    # Isolated dots only. Omit merged symbols near 1941–42 for women.
    lab, _ = ndimage.label(a<210,np.ones((3,3)))
    dots=[]
    for ys,xs in ndimage.find_objects(lab):
        if not (56 <= xs.start and y_top<=ys.start<y_bottom): continue
        if not (3<=xs.stop-xs.start<=6 and 3<=ys.stop-ys.start<=6):continue
        dy,dx=ndimage.center_of_mass(255-a[ys,xs])
        dots.append((xs.start+dx,ys.start+dy))
    xx,yy=np.array(sorted(dots)).T
    assert abs(xx[0]-x[0])<2 and abs(xx[-1]-x[-1])<6
    # Estimate heights at annual positions from the piecewise-linear segments.
    basis=np.column_stack([np.interp(xx,x,v) for v in np.eye(n)])
    y,_,rank,_=np.linalg.lstsq(basis,yy,rcond=None)
    assert rank==n and np.max(abs(basis@y-yy))<0.65
    r=np.polyval(y_to_r,y)
    print(pair, len(xx),'dots. Max residual in pixels:',round(max(abs(basis@y-yy)),3))
    print('Last x, observed and fitted axis:',xx[-1], x[-1])
    print('Approximate r:',r.round(3),'mean',np.mean(r))
    for j,value in enumerate(r):
        rows.append([1940+j,format(value,'.3f'),pair,age,'Sweden','Dahlberg (2013)',fig,238+fig,'Digitized from dotted line; approximate',source])
with (out/'Dahlberg-2013-cohorts.csv').open('w',encoding='utf-8',newline='') as f:
    w=csv.writer(f)
    w.writerow(['year','corr','pair','age_at_measurement','population','paper','source_figure','page','method','doi'])
    w.writerows(rows)
