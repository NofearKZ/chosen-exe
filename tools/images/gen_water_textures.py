import numpy as np
from PIL import Image
N=512
y,x=np.mgrid[0:N,0:N]/N*2*np.pi
rng=np.random.default_rng(7)
def tile_noise(freqs):
    v=np.zeros((N,N))
    for f in freqs:
        for _ in range(4):
            a,b=rng.integers(-f,f+1,2)
            if a==0 and b==0: continue
            ph=rng.uniform(0,2*np.pi)
            v+=np.sin(a*x+b*y+ph)/f
    return v
# domain warp, all integer frequencies -> seamless
w1=tile_noise([2,3,4]); w2=tile_noise([2,3,5])
u=x+0.55*w1; vv=y+0.55*w2
c=np.zeros((N,N))
for k in range(5):
    a,b=rng.integers(-6,7,2)
    if a==0 and b==0: a=3
    c+=np.sin(a*u+b*vv+rng.uniform(0,6.28))
c/=5
lines=np.clip(1-np.abs(c)*3.2,0,1)**3
img=np.zeros((N,N,4),np.uint8)
img[...,0]=210;img[...,1]=245;img[...,2]=255
img[...,3]=(lines*235).astype(np.uint8)
Image.fromarray(img,'RGBA').save('water_caustics.png')
# ripple normal-ish shading texture (soft swells, seamless)
s=tile_noise([3,4,6,8]); s=(s-s.min())/(s.max()-s.min())
img2=np.zeros((N,N,4),np.uint8)
img2[...,0]=(40+s*60).astype(np.uint8);img2[...,1]=(110+s*80).astype(np.uint8);img2[...,2]=(125+s*80).astype(np.uint8)
img2[...,3]=(60+s*120).astype(np.uint8)
Image.fromarray(img2,'RGBA').save('water_swell.png')
# ring for ripple particles
M=256
yy,xx=np.mgrid[0:M,0:M]; r=np.hypot(xx-M/2+0.5,yy-M/2+0.5)/(M/2)
ring=np.exp(-((r-0.82)/0.06)**2)+0.45*np.exp(-((r-0.62)/0.05)**2)
ring=np.clip(ring,0,1)*(r<1)
im3=np.zeros((M,M,4),np.uint8); im3[...,:3]=255; im3[...,3]=(ring*255).astype(np.uint8)
Image.fromarray(im3,'RGBA').save('water_ring.png')
print('ok')
