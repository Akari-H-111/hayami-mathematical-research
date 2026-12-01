import sympy as sp, numpy as np, mpmath as mp
# Heisenberg Gram identities (Opus A)
a,b,c,d=sp.symbols('a b c d',real=True)
u=a+sp.I*b; v=c+sp.I*d
D2=sp.Matrix([[1-v,u-1,-1],[0,0,u-1],[0,0,v-1]])
G=(D2*D2.H).applyfunc(sp.expand)
s2=sp.expand(abs(1-u)**2+abs(1-v)**2)
s2=sp.expand((1-a)**2+b**2+(1-c)**2+d**2)
tr=sp.simplify(G.trace()-(1+2*s2)); print('trace-(1+2s^2)=',tr)
m2=sum(G.extract([i,j],[i,j]).det() for i,j in [(0,1),(0,2),(1,2)])
print('minor-sum - s^4 =',sp.factor(sp.expand(m2-s2**2)))
print('det G =',sp.factor(sp.expand(G.det())))
print('minor-sum - s^4 on unit circle:',sp.simplify(sp.expand(m2-s2**2).subs({b**2:1-a**2,d**2:1-c**2})))
# Theorem E numerics
x=(np.sqrt(5)-1)/2; N=200000; q=np.arange(1,N+1); t=np.exp(2j*np.pi*q*x)
L=lambda P: np.mean(np.log(np.abs(np.polyval(P,t))))
leh=[1,1,0,-1,-1,-1,-1,-1,0,1,1]
r=np.roots(leh); uni=r[np.abs(np.abs(r)-1)<1e-9]
print('Lehmer L(1)=',sum(leh),' #unimodular roots=',len(uni),' angles/2pi=',np.round(np.sort(np.angle(uni)/2/np.pi),6))
mL=np.log(max(abs(r)))
for name,P,m in [('3_1',[1,-1,1],0.0),('4_1',[1,-3,1],np.log((3+np.sqrt(5))/2)),('5_2',[2,-3,2],np.log(2)),('Lehmer',leh,mL)]:
    print(name,'Cesaro log|Delta|=',round(L(P),6),' m(Delta)=',round(m,6),' log|tau| mean=',round(L(P)-L([1,-1]),6))
# R_2 bouquet: Catalan 4G/pi
rng=np.random.default_rng(1); X=rng.random(2); Q=np.arange(1,N+1)[:,None]*X
P=np.sum(np.abs(np.exp(2j*np.pi*Q)-1)**2,axis=1)
print('R_2 Cesaro log P=',round(np.mean(np.log(P)),5),' 4G/pi=',round(4*float(mp.catalan)/np.pi,5))
