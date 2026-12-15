"""Generate the Sindri scene. Weave controls the interface layout."""
import json
from pathlib import Path
assets=Path(__file__).resolve().parents[1]/'assets'
entities=[]
def entity(name,components,**extra):
    entities.append(dict(id=name,name=name,components=components,**extra))
entity('camera',{'sindri.camera':dict(projection='orthographic',vertical_size=2,near=.1,far=100,fit='height')},
       transform_3d=dict(position=[0,0,10],scale=[1,1,1]))
def plane(name,asset,shader,script,layer):
    entity(name,{'sindri.sprite':dict(texture='art/'+asset+'.png',layer=layer,tint=[1.,1.,1.,1.],
           shader='shaders/'+shader+'.wgsl',shader_params=[1.778,0.,16.15,0.]),
           'sindri.script':dict(source='scripts/lake.decay',script=script,properties={})},
           transform_3d=dict(position=[0,0,0],scale=[3.556,2,1]))
plane('lake','lake','lake','Lake',0)
plane('shore','white','shore','Shore',1)
plane('rod','white','fishing','Rod',2)
def ui(name,classes,words=None,parent='hud',button=False,image=None,fill=False,border=None):
    comps={'weave.style':{'classes':classes.split()}}
    props=dict(layer=100+len(entities),anchor='center')
    if words is not None:
        font='AlegreyaSC-Bold' if 'title' in classes else 'AlegreyaSans-Bold'
        comps['sindri.ui.text']=dict(text=words,font='fonts/'+font+'.ttf',font_size=.04,color=[1,1,1,1],**props)
    elif image:
        comps['sindri.ui.image']=dict(texture='art/'+image+'.png',tint=[1,1,1,1],**props)
        if border:
            comps['sindri.ui.image'].update(draw='sliced',border_scale=border/360)
        if fill: comps['sindri.ui.image']['fill']={'amount':.5,'from':'left'}
    else:
        comps['sindri.ui.shape']=dict(kind='rect',fill=[0,0,0,0],stroke=[0,0,0,0],stroke_width=0.,corner_radius=0.,**props)
    if button: comps['sindri.ui.button']={'label':name}
    entity(name,comps,parent=parent)
entity('hud',{'weave.style':{'classes':['hud']}})
def icon(name,art,parent,style='icon'):
    ui(name,style,parent=parent,image='ui/'+art)

ui('brand','row brand',image='ui/teal',border=.36)
icon('emblem','trout','brand','emblem')
ui('lettering','column lettering',parent='brand')
ui('logo','title','Stillwater','lettering')
ui('clock','caption','Pineglass Lake  ·  16:10','lettering')
ui('tools','row tools')
for key,label in [('coins','Upgrades'),('journal','Journal'),('tackle','Tackle')]:
    ui(key,'row tab',parent='tools',button=True,image='ui/teal',border=.235)
    icon(key+'-icon',key,key)
    if key=='coins':
        ui('balance-box','column balance-box',parent=key)
        ui('shop-title','tab-label',label,'balance-box')
        ui('coins-text','balance','0 coins','balance-box')
    else:
        ui(key+'-text','tab-label',label,key)
ui('travel','row glass travel',button=True)
icon('compass','compass','travel','compass')
ui('destination','destination','Fly to Starfall','travel')
ui('status','glass row status')
ui('income','income','Next boss in 5','status')
ui('control','column control')
ui('hint','glass hint row',parent='control')
ui('hint-text','hint-text','Tap the lake to cast','hint')
ui('cast','row gold',parent='control',button=True,image='ui/amber',border=.32)
icon('float-icon','bobber','cast','cast-icon')
ui('verb','action','Cast line','cast')
ui('meters','column meters',image='ui/teal',border=.21)
for key,label in [('reeled','Reeled'),('tension','Tension')]:
    ui(key+'-row','row meter',parent='meters')
    ui(key+'-label','metric',label,key+'-row')
    ui(key+'-track','track row',parent=key+'-row')
    ui(key,'fill '+key,parent=key+'-track',image='white',fill=True)
ui('shade','shade')
ui('modal','column modal',image='ui/teal',border=.62)
icon('gear-art','reel','modal','gear-art')
ui('eyebrow','eyebrow','Catch journal','modal')
ui('name','title fish-title','Rainbow trout','modal')
ui('plate','plate row',parent='modal',image='ui/paper',border=.34)
for i in range(8):
    ui('fish-'+str(i),'fish',parent='plate',image='fish-'+str(i))
ui('detail','detail','Best catch','modal')
ui('extra','detail','Look for fish by the reeds','modal')
ui('pager','row pager',parent='modal')
for key,label in [('prev','Prev'),('next','Next')]:
    ui(key,'glass row page',parent='pager',button=True)
    ui(key+'-label','tab-text',label,key)
for key,label in [('upgrade','Upgrade'),('sound','Sound on'),('close','Back to fishing')]:
    ui(key,'row gold smaller',parent='modal',button=True,image='ui/amber',border=.24)
    ui(key+'-label','action smaller-text',label,key)
ui('market','column market',image='ui/teal',border=.6)
ui('ledger','ledger','0 coins','market')
ui('departments','row departments',parent='market')
for key,label in [('backshop','<'),('aisle','Fleet'),('forwardshop','>')]:
    if key=='aisle':
        ui(key,'title aisle',label,'departments')
    else:
        ui(key,'row nav',parent='departments',button=True)
        ui(key+'-text','nav-text',label,key)
ui('index','index','1 / 10','market')
for i in range(4):
    key='buy'+str(i)
    ui(key,'row offer',parent='market',button=True)
    for department in range(10):
        art='item-'+str(department*4+i)
        icon(art,art,key,'merch')
    ui(key+'-info','column info',parent=key)
    ui(key+'-name','item','Otter',key+'-info')
    ui(key+'-desc','effect','Income',key+'-info')
    ui(key+'-tag','column tag',parent=key)
    ui(key+'-cost','cost','10',key+'-tag')
    ui(key+'-qty','qty','Buy 1',key+'-tag')
ui('actions','row actions',parent='market')
for key,label in [('bulk','Buy 1'),('haul','Haul +1'),('resume','Fish')]:
    ui(key,'row shopbtn '+key,parent='actions',button=True,image='ui/amber' if key=='haul' else None,border=.19)
    ui(key+'-text','shoplabel',label,key)
(assets/'lake.scene').write_text(json.dumps(dict(format_version=10,metadata={'name':'Stillwater'},entities=entities),indent=2)+'\n')
