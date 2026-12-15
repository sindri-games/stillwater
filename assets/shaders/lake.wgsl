// All layers use the same sky function, including the reflected ray.
fn hash(p: vec2f) -> f32 {
    var v = fract(p.xyx * vec3f(.1031,.1030,.0973));
    v += vec3f(dot(v,v.yzx+vec3f(33.33)));
    return fract((v.x+v.y)*v.z);
}

fn noise(p: vec2f) -> f32 {
    let i = floor(p);
    let f = smoothstep(vec2f(0),vec2f(1),fract(p));
    return mix(mix(hash(i), hash(i+vec2f(1,0)),f.x),
               mix(hash(i+vec2f(0,1)),hash(i+vec2f(1)),f.x),f.y);
}

fn paint(base: vec3f, uv: vec2f, origin: vec2f, size: vec2f) -> vec3f {
    if any(uv<vec2f(0)) || any(uv>vec2f(1)) {return base;}
    let pixel = sample_sprite((origin+vec2f(.5)+uv*(size-vec2f(1)))/2048.);
    return mix(base,pixel.rgb,pixel.a);
}

fn wind(x:f32,t:f32) -> f32 {
    return .42+.43*sin(t*1.75-x*9.)+.19*sin(3.*t-x*17.)+.2*cos(t*.72+x*13.);
}

// Tapered trunk and layered boughs. Flex increases with distance from the root.
// Returns coverage and a painterly light term: bough tips catch the light on the lit side.
fn pine(p:vec2f, h:f32, seed:f32, t:f32) -> vec2f {
    let v=p.y/h;
    if v<0. || v>1. {return vec2f(0.);}
    let bend=wind(seed,t-v*.3);
    let x=p.x/h-.057*v*v*bend;
    let tier=fract(v*12.+x*bend*1.8+seed);
    let edge=(1.-v)*(.15+.09*tier)+.008+.021*sin(v*184.+seed*20.)+.018*noise(p*315.);
    let mask=1.-smoothstep(edge,edge+.007,abs(x));
    let lit=smoothstep(.25,1.,tier)*smoothstep(.6*edge,-edge,x)+.35*smoothstep(.5*edge,edge,abs(x));
    return vec2f(mask,clamp(lit,0.,1.));
}

fn skyline(p:vec2f,aspect:f32,t:f32,day:f32,sun:vec2f,solar:f32,warm:f32) -> vec3f {
    let uv=vec2f(p.x,p.y/.406);
    let blue=mix(vec3f(.008,.013,.055),vec3f(.11,.42,.74),day);
    let top=mix(blue,vec3f(.69,.29,.34),warm*day);
    let horizon=mix(vec3f(.15,.094,.26),vec3f(1.,.71,.36),day);
    var c=mix(top,horizon,smoothstep(-.1,.9,uv.y));
    let stars=hash(floor(p*vec2f(aspect,1.)*480.));
    c+=vec3f(smoothstep(.999,.99999,stars)*(1.-day)*(.6+.28*sin(6500.*stars+t*2.)));
    let r=length((p-sun)*vec2f(aspect,1.));
    let glow=mix(vec3f(.48,.7,1.),vec3f(1.,.69,.22),solar);
    c+=glow*.63*exp(-12.*r);
    c=mix(c,glow+vec3f(.1,.21,.2),1.-smoothstep(.035,.0365,r));
    for(var i=0;i<6;i++){
        let f=f32(i);
        let width=.47+.31*hash(vec2f(f,9));
        let x=fract(.31+f*.381+t*(.004+.0013*f))*(aspect+width)-width;
        let y=.095*sin(f*27.)+.033;
        let local=(vec2f(p.x*aspect,p.y)-vec2f(x,y))/vec2f(width,width*.42);
        let layer=paint(c,local,vec2f(f32(i%2)*895.,974.+f32((i/2)%2)*446.),vec2f(887,440));
        c=mix(c,layer,.28+.49*warm);
    }
    let ridgeU=(p.x-.38)*min(1.,aspect/1.15)+.38;
    c=paint(c,vec2f(ridgeU,(uv.y-.197)/.81),vec2f(0),vec2f(2048,480));
    let width=min(aspect*.56,.676);
    let shore=vec2f(p.x*aspect/width+.055,1.-(.406-p.y)/(.468*width));
    c=paint(c,shore,vec2f(0,490),vec2f(1000,468));
    if p.x>.68 {
        let x=min(p.x,1.-p.x)*aspect;
        let gap=min(.028,aspect*.019);
        let behind=c;
        // Far trees first so the tall near ones overlap them; distance adds the valley haze.
        for(var i=13;i>=0;i--){
            let f=f32(i);
            let dx=x-f*gap;
            let height=(.16+.185*hash(vec2f(f,3)))*(1.-.063*f);
            let tree=pine(vec2f(dx,.407-p.y),height,p.x-dx/aspect,t);
            if tree.x<=0. {continue;}
            let v=clamp((.407-p.y)/height,0.,1.);
            let grain=.14*noise(p*182.)+.25*hash(vec2f(f,3));
            var green=mix(vec3f(.012,.045,.036),vec3f(.07,.16,.09),.35+.45*v+grain);
            green+=vec3f(.3,.34,.13)*tree.y*(.45+.5*warm);
            let haze=.62*f/13.;
            green=mix(green,mix(behind,vec3f(.42,.38,.52),.4),haze);
            c=mix(c,green,tree.x);
        }
        // Mossy bank under the trees so they stand on land, not in mist.
        let extent=13.*gap+.05;
        let top=.399-.005*noise(vec2f(p.x*aspect*55.,1.))-.004*smoothstep(extent*.5,0.,x);
        if x<extent && p.y>top {
            let rock=noise(vec2f(p.x*aspect*140.,p.y*900.));
            var bank=mix(vec3f(.035,.05,.03),vec3f(.16,.15,.1),rock*.8);
            bank=mix(bank,vec3f(.24,.26,.12),smoothstep(top+.003,top,p.y)*.7);
            c=mix(c,bank,smoothstep(extent,extent-.04,x));
        }
    }
    let night=mix(vec3f(.085,.12,.24),vec3f(1),day);
    let window=step(.58,c.r)*step(c.b,.16)*step(.52,shore.y)*step(shore.x,.62);
    return mix(c*night,c,max(window,(1.-solar)*(1.-smoothstep(.03,.095,r))));
}

fn sprite_shader(input:SpriteShaderInput) -> vec4f {
    let p=input.local_uv;
    let aspect=input.params.x;
    let t=input.params.y;
    let phase=(input.params.z-6.)*.2617994;
    let altitude=sin(phase);
    let solar=step(0.,altitude);
    let day=clamp(.53+altitude*2.8,0.,1.);
    let warm=clamp(1.3-abs(altitude)*1.4,0.,1.);
    let sun=vec2f(.5-.35*cos(phase)*(2.*solar-1.),.296-.264*abs(altitude));
    if p.y<.406 {return vec4f(skyline(p,aspect,t,day,sun,solar,warm),1);}
    let d=(p.y-.406)/.594;
    let world=vec2f((p.x-.5)*aspect*15.,-7.)/(d+.27);
    let fine=noise(world*vec2f(3,8)-vec2f(1.6,2)*t);
    let swell=noise(world*vec2f(.95,3.4)+vec2f(-.83,1.35)*t);
    let roll=sin(world.x*1.8+world.y*6.-t*2.1)+sin(world.y*8.+t*2.9);
    let slope=(.49*swell+.3*fine-.395+.064*roll)*(.84+.32*wind(p.x,t));
    let spread=smoothstep(0.,.21,d);
    let ray=vec2f(p.x+(fine-.5)*.032*spread/aspect,.406-d*.54+spread*slope*.23);
    let reflection=skyline(clamp(ray,vec2f(0),vec2f(1,.4059)),aspect,t,day,sun,solar,warm);
    let depth=noise(world*.30+vec2f(t*.12,0));
    var pool=mix(vec3f(.002,.047,.078),vec3f(.005,.34,.31),depth*.66+.17);
    pool*=mix(.105,1.,day)*(.85+slope*.85+.13*swell);
    var c=mix(pool,reflection,.74*exp(-d*5.)+.033);
    let dx=(p.x-sun.x)*aspect;
    let lane=exp(-abs(dx+slope*.19)*17./(.45+d));
    let shine=lane*(.16+2.6*smoothstep(.045,.29,slope)+smoothstep(.76,.92,fine));
    let light=mix(vec3f(.23,.4,.69),vec3f(1.85,.83,.21),solar);
    c+=shine*light*smoothstep(.02,.39,abs(altitude));
    c+=vec3f(.38,.67,.73)*smoothstep(.33,.47,slope)*(.12+.41*day);
    let pier=vec2f((p.x-.5)*aspect/min(aspect*.91,.72)/max(.1,.8+1.8*(p.y-.89))+.5,(p.y-.89)/.11);
    c=paint(c/mix(.24,1.,day),pier,vec2f(0,1900),vec2f(650,108))*mix(.24,1.,day);
    return vec4f(c,1.);
}
