"""Generate the sensitivity-analysis forest plot from native R estimates."""
from pathlib import Path
import sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle, FancyArrowPatch, Polygon
from PIL import Image
import pandas as pd
import numpy as np
BASE=Path(__file__).resolve().parent
OUT=Path(sys.argv[1]) if len(sys.argv)>1 else BASE
OUT.mkdir(parents=True,exist_ok=True)
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':8,'axes.unicode_minus':True})
def save(fig,name):
    fig.savefig(OUT/(name+'.tif'),dpi=600,facecolor='white',pil_kwargs={'compression':'tiff_lzw'})
    fig.savefig(OUT/(name+'_preview.png'),dpi=160,facecolor='white')
    plt.close(fig)
# Figure 3: estimates from archived R models and the new offset sensitivity model.
ref=pd.read_csv(BASE.parent.parent/'results'/'Figure3_R_estimates.csv')
fig=plt.figure(figsize=(4248/600,2250/600)); ax=fig.add_axes([.34,.22,.31,.66]);ax.set_xlim(-.8,1.2);ax.set_ylim(-.4,5.4);ax.invert_yaxis();ax.set_yticks([]);ax.set_xticks([-.5,0,.5,1]);ax.set_xlabel('Hedges’ g',fontsize=9);ax.axvline(0,color='#555555',lw=.8);ax.axvline(.2,color='#777777',lw=.9,ls=':');ax.spines[['left','top','right']].set_visible(False)
labels=['Mechanical FRT','Randomized trials','Excluding high/serious risk','Excluding offsets ≥1 m¹','Active comparator','Passive/usual comparator']
def fmt(v):return f'{v:.3f}'.replace('-','−')
for i,r in ref.iterrows():
    ax.plot([r.pi_lower,r.pi_upper],[i,i],color='#777777',lw=1,zorder=2)
    ax.vlines([r.pi_lower,r.pi_upper],i-.08,i+.08,color='#777777',lw=1,zorder=2)
    ax.plot([r.ci_lower,r.ci_upper],[i,i],color='black',lw=2.1,zorder=3)
    if i==0:ax.add_patch(Polygon([[r.ci_lower,i],[r.estimate,i-.135],[r.ci_upper,i],[r.estimate,i+.135]],color='black',zorder=4))
    else:ax.plot(r.estimate,i,marker='s',mec='black',mfc='white',ms=5.3,mew=1,zorder=4)
    y=fig.transFigure.inverted().transform(ax.transData.transform((0,i)))[1]
    fig.text(.012,y,labels[i],va='center',fontsize=8)
    fig.text(.29,y,f'{int(r.effects)} / {int(r.study_clusters)}',ha='center',va='center',fontsize=8)
    fig.text(.75,y,f'{fmt(r.estimate)} [{fmt(r.ci_lower)}, {fmt(r.ci_upper)}]',ha='center',va='center',fontsize=7.6)
    fig.text(.922,y,f'[{fmt(r.pi_lower)}, {fmt(r.pi_upper)}]',ha='center',va='center',fontsize=7.6)
for x,t,ha in [(.012,'Analysis','left'),(.29,'Effects /\nstudies','center'),(.75,'g [95% CR2 CI]','center'),(.922,'95% PI','center')]:fig.text(x,.95,t,ha=ha,va='center',fontsize=8.5,fontweight='bold')
fig.text(.012,.07,'¹ Retains unclear and non-applicable gate offsets. Thick lines: 95% confidence intervals; capped lines: 95% prediction intervals.',fontsize=7.4)
fig.text(.012,.03,'Dotted line: g = 0.20. Positive effects favor mechanical flywheel resistance training (FRT).',fontsize=7.4)
save(fig,'Figure3')
