"""Generate the PRISMA flow diagram from documented search counts."""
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
# Figure 1: v1.2.0 geometry, with the final documented citation accounting.
fig=plt.figure(figsize=(4251/600,6825/600)); ax=fig.add_axes([.006,.006,.988,.988]);ax.set_xlim(0,510);ax.set_ylim(870,0);ax.axis('off')
light='#e3eaf1'; ink='#202020'
def box(x,y,w,h,s,fill='white',size=8,bold=False,dashed=False,rot=0):
    ax.add_patch(Rectangle((x,y),w,h,facecolor=fill,edgecolor=ink,linewidth=.65,linestyle=(0,(4,3)) if dashed else '-',zorder=3))
    ax.text(x+w/2,y+h/2,s,ha='center',va='center',fontsize=size,fontweight='bold' if bold else 'normal',rotation=rot,linespacing=1.18,zorder=4)
def line(points,arrow=False,dashed=False):
    a=np.array(points);ls=(0,(4,3)) if dashed else '-'
    if arrow:
        if len(a)>2:ax.plot(a[:-1,0],a[:-1,1],color=ink,lw=.65,ls=ls,zorder=1)
        ax.add_patch(FancyArrowPatch(a[-2],a[-1],arrowstyle='-|>',mutation_scale=8,linewidth=.65,color=ink,linestyle=ls,shrinkA=0,shrinkB=0,zorder=2))
    else:ax.plot(a[:,0],a[:,1],color=ink,lw=.65,ls=ls,zorder=1)
for y,h,s in [(40,86,'Identification'),(137,107,'Screening'),(257,174,'Eligibility'),(447,304,'Revision searches'),(775,85,'Included')]:box(4,y,19,h,s,light,8.3,True,rot=90)
box(32,7,228,23,'Formal database search (26 Aug 2026)',light,8.7,True)
box(277,7,228,23,'Database update (1 Sep 2026)',light,8.7,True)
box(32,40,228,47,'Records identified (n = 467)\nPubMed (77); Embase (72); Scopus (112)\nWeb of Science (141); SPORTDiscus (65)')
box(277,40,228,47,'Records identified (n = 1,900)\nPubMed (618); Embase (570); Scopus (267)\nWeb of Science (293); SPORTDiscus (152)')
box(157,97,103,29,'Duplicates removed\n(n = 303)')
box(402,94,103,35,'Duplicates (1,006)\nPrior overlap (173)')
box(32,137,110,28,'Records screened\n(n = 164)')
box(157,137,103,28,'Records excluded\n(n = 111)')
box(277,137,110,28,'New records classified\n(n = 721)')
box(402,137,103,28,'Excluded (706)\nSecondary (10)')
box(157,176,103,33,'Not sought (n = 9)\nRegistry/ongoing (3)\nSecondary only (6)',size=7.7)
box(32,218,110,26,'Reports sought\n(n = 44)')
box(157,218,103,26,'Reports not retrieved\n(n = 2)')
box(277,218,110,26,'Initially classified\nfor inclusion (n = 5)')
box(402,218,103,26,'Flying / maximal-speed\nevidence (2)',size=7.6)
box(32,257,110,29,'Reports assessed\n(n = 42)')
box(157,257,103,29,'Reports excluded (n = 1)\nChange-of-direction test',size=7.4)
box(32,299,110,32,'Reports retained (n = 41)\n30 primary reports\n30 study clusters',size=7.6)
box(277,299,110,32,'3 additional standing-start\nstudy clusters',size=7.7)
box(32,349,473,27,'Studies in original review (n = 33)',light,9,True)
box(32,395,114,36,'Previously included\nstudies retained\n(n = 30)')
box(162,395,343,36,'Not retained (n = 3)\nMotor-driven device (1); device eligibility unconfirmed (2)')
# Keep the two original database pathways. Add a third registry branch and a separate dated bibliography note.
box(32,447,151,28,'OpenAlex citation search\n(30 Nov 2026)',light,8.0,True)
box(193,447,151,28,'ClinicalTrials.gov\n(30 Nov 2026)',light,8.0,True)
box(354,447,151,28,'WHO ICTRP\n(5 Dec 2026)',light,8.0,True)
box(32,487,151,60,'Distinct citation links (3,209)\nUnique work IDs (1,744)\nMatched earlier records (146)\nSeeds resolved: 39/40',size=7.5)
box(193,487,151,60,'Registry records (209)\nDuplicates (33)\nUnique NCT IDs (176)\nPrior Embase matches (5)',size=7.5)
box(354,487,151,60,'Query-hit records (81)\nExported main entries (79)\nRepeated query entries (11)\nUnique main IDs (68)',size=7.5)
box(32,559,151,55,'Unmatched work IDs (1,598)\nOther works: no direct\nevidence (1,592)\nHistorical stage counts NR',size=7.3,dashed=True)
box(193,559,151,55,'Unmatched NCT IDs (171)\nHistorical stage counts\nnot fully recoverable',size=7.5,dashed=True)
box(354,559,151,55,'Prior CT.gov matches (32)\nUnmatched main IDs (36)\nNot eligible (34); linked (1)\nPotentially relevant (1)',size=7.4)
box(32,626,151,46,'New studies (5)\nAdditional result report (1)\nfrom an existing cohort',size=7.5)
box(193,626,151,46,'No additional confirmed\neligible independent study\n(n = 0)',size=7.6)
box(354,626,151,46,'No additional confirmed\neligible independent study\n(n = 0)',size=7.6)
box(32,687,151,61,'Separate reference-list check\n(5 Dec 2026): 76 references\n49 matched; 27 screened\nNo new eligible study;\nforward search incomplete',size=7.1,dashed=True)
box(193,687,312,61,'Across both registry searches\n212 distinct main registration IDs (176 + 68 − 32)\n3 registrations linked to included studies;\n3 potentially relevant registrations with unresolved\neligibility or usable results',size=7.5)
box(32,775,473,38,'Studies included (n = 35)\nDirect evidence reports (36); ancillary records (9)',light,9,True)
box(32,829,473,31,'Quantitative synthesis: 33 studies (62 effect estimates)\nNarrative synthesis only: 2 studies',size=9)
for pts in [[(146,30),(146,40)],[(391,30),(391,40)],[(87,87),(87,137)],[(87,111.5),(157,111.5)],[(332,87),(332,137)],[(332,111.5),(402,111.5)],[(142,151),(157,151)],[(387,151),(402,151)],[(87,165),(87,218)],[(87,192.5),(157,192.5)],[(142,231),(157,231)],[(87,244),(87,257)],[(142,271.5),(157,271.5)],[(87,286),(87,299)],[(332,165),(332,218)],[(387,231),(402,231)],[(332,244),(332,299)],[(268.5,340),(268.5,349)],[(268.5,386),(89,386),(89,395)],[(268.5,386),(333.5,386),(333.5,395)],[(268.5,762),(268.5,775)],[(268.5,813),(268.5,829)]]:line(pts,True)
for pts in [[(87,331),(87,340),(332,340),(332,331)],[(268.5,376),(268.5,386)],[(89,431),(89,438),(25,438),(25,762),(268.5,762)],[(107.5,672),(107.5,679),(187,679),(187,762),(268.5,762)]]:line(pts)
for x in [107.5,268.5,429.5]:
    line([(x,475),(x,487)],True)
    line([(x,547),(x,559)],True,x!=429.5)
    line([(x,614),(x,626)],True,x!=429.5)
# The later check is linked to the unresolved seed, not part of the historical denominator.
line([(32,517),(29,517),(29,718),(32,718)],True,True)
line([(268.5,672),(268.5,687)],True);line([(429.5,672),(429.5,687)],True)
save(fig,'Figure1')
