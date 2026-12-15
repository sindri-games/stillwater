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

// The cabin atlas has uninterrupted foliage before the gable and beyond the dock.
// Join those two stretches in the shadow of the undergrowth.
fn headland(base:vec3f,p:vec2f,aspect:f32,t:f32)->vec3f{
    let width=min(.39*aspect,.53);
    let u=(1.-p.x)*aspect/width;
    if u>1. {return base;}
    let h=(.406-p.y)/width;
    let sway=.014*h*h*wind(u,t);
    let seam=u+.036*noise(vec2f(h*41.,u*16.))+sway;
    let bough=mix(.025+.46*u,.201-abs(.201-(.025+.46*u))-.028*smoothstep(.38,.46,u),smoothstep(.29,.36,h));
    let near=paint(base,vec2f(bough+sway,1.-h*1.55),vec2f(0,490),vec2f(1000,468));
    let far=paint(base,vec2f(max(.693,.69+.56*(u-.45)+sway),1.-h*1.07),vec2f(0,490),vec2f(1000,468));
    return mix(near,far,smoothstep(.453,.476,seam+.013*smoothstep(.33,.47,h)));
}

fn orbit(p:vec2f,aspect:f32,t:f32)->vec3f{
    let q=vec2f((p.x-.5)*aspect,p.y);
    let fog=q*vec2f(3.,7.)+vec2f(t*.013,0.);
    let cloud=noise(fog)+.48*noise(fog*2.5)+.22*noise(fog*6.)+.09*noise(fog*14.);
    let belt=exp(-abs(q.y-.25+q.x*.22+.13*(cloud-.9))*13.);
    var c=vec3f(.004,.002,.035)+vec3f(.15,.024,.25)*cloud*cloud*belt;
    c+=vec3f(.035,.36,.62)*pow(p.y/.406,6.);
    let star=hash(floor(q*450.));
    c+=vec3f(1.,.89,.71)*smoothstep(.995,1.,star)*(.65+.35*sin(star*4500.+t*3.));
    // Perspective rings cross the illuminated hemisphere and disappear behind it.
    let v=q-vec2f(-min(.18,aspect*.09),.204+.009*sin(.16*t));
    let r=length(v);
    let disk=vec2f(dot(v,vec2f(.97,-.24)),dot(v,vec2f(.24,.97)));
    let ring=length(disk*vec2f(1.,5.));
    c+=vec3f(.23,.09,.37)*exp(-35.*abs(r-.143));
    if r<.143 {
        let n=vec3f(v,sqrt(max(0.,.143*.143-r*r)))/.143;
        let light=clamp(dot(n,vec3f(.79,-.52,.32)),0.,1.);
        let band=disk.y*66.+noise(v*46.+vec2f(t*.03,0.))*.86+n.z*.9;
        let gas=mix(vec3f(.39,.067,.32),vec3f(1.,.59,.26),.52+.32*sin(band)+.14*sin(5.*band));
        c=vec3f(.03,.009,.095)+gas*light+vec3f(.46,.36,.85)*pow(1.-n.z,3.);
    }
    if (disk.y>0. || r>.143) && ring>.173 && ring<.315 {
        let dust=.58+.23*sin(ring*510.)+.14*sin(ring*1230.);
        c=mix(c,vec3f(1.,.65,.43),dust*smoothstep(.002,.008,abs(ring-.253)));
    }
    let moon=q-vec2f(.21+.06*sin(.07*t),.241+.06*cos(.07*t));
    if length(moon)<.033 {c=mix(vec3f(.05,.025,.18),vec3f(.43,.98,1.),smoothstep(-.009,.028,moon.x-moon.y*.56));}
    let comet=q-vec2f(fract(t*.083)*(aspect+.5)-aspect*.5-.25,.04+.31*fract(t*.083));
    let tail=vec2f(comet.x,comet.y-comet.x*.31/(aspect+.5));
    c+=vec3f(.6,.95,1.)*exp(-length(tail*vec2f(select(16.,300.,tail.x>0.),560.)));
    return c;
}

// Basalt ridges around a caldera. The same flow is reflected below the vent.
fn caldera(p:vec2f,aspect:f32,t:f32)->vec3f{
    let x=(p.x-.5)*aspect;
    let q=vec2f(x,p.y);
    let smoke=noise(q*9.+vec2f(t*.11,t*.32))+.43*noise(q*24.+vec2f(0,t*.53));
    var c=mix(vec3f(.075,.009,.083),vec3f(1.,.24,.04),p.y*2.38)*(.36+.72*smoke);
    let sun=length(q-vec2f(-.27,.227));
    c+=vec3f(1.,.61,.13)*(exp(-sun*11.)+1.-smoothstep(.078,.081,sun));
    let d=x-.08;
    let summit=.16+.008*noise(vec2f(x*102.,0.));
    let slope=summit+max(0.,abs(d)-.065)*.68+.032*noise(q*25.);
    let vent=exp(-length(vec2f(d*8.,(p.y-.175)*16.)));
    c+=vec3f(1.,.32,.03)*vent*smoke*2.9;
    if p.y>slope {
        let strata=noise(vec2f(d*76./(.38+p.y*3.),p.y*4.));
        c=vec3f(.061,.012,.046)*(.4+strata);
        let lava=abs(strata-.49+.065*noise(q*54.-vec2f(0.,t*1.4)));
        c+=vec3f(1.,.14,.006)*(exp(-lava*23.)+2.*exp(-90.*(p.y-slope)))*(1.2-p.y*2.4);
    }
    for(var i=0;i<3;i++){
        let f=f32(i);
        let y=.355+.038*f-.11*noise(vec2f(x*(6.+f*3.),f))-.017*noise(vec2f(87.*x,f))+.089*exp(-abs(d)*6.);
        if p.y>y {c=vec3f(.108,.014,.044)*(.99-f*.43)+vec3f(.38,.046,.002)*exp(-64.*(.406-p.y));}
    }
    return c;
}

fn skyline(p:vec2f,aspect:f32,t:f32,day:f32,sun:vec2f,solar:f32,warm:f32,space:bool,hot:bool) -> vec3f {
    if hot {return caldera(p,aspect,t);}
    if space {return orbit(p,aspect,t);}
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
    c=headland(c,p,aspect,t);
    let night=mix(vec3f(.085,.12,.24),vec3f(1),day);
    let window=step(.58,c.r)*step(c.b,.16)*step(.52,shore.y)*step(shore.x,.62);
    return mix(c*night,c,max(window,(1.-solar)*(1.-smoothstep(.03,.095,r))));
}

fn sprite_shader(input:SpriteShaderInput) -> vec4f {
    let p=input.local_uv;
    let aspect=input.params.x;
    let t=input.params.y;
    let space=input.params.w>.5;
    let hot=input.params.w>1.5;
    let phase=(input.params.z-6.)*.2617994;
    let altitude=sin(phase);
    let solar=step(0.,altitude);
    let day=clamp(.53+altitude*2.8,0.,1.);
    let warm=clamp(1.3-abs(altitude)*1.4,0.,1.);
    let sun=vec2f(.5-.35*cos(phase)*(2.*solar-1.),.296-.264*abs(altitude));
    if p.y<.406 {return vec4f(skyline(p,aspect,t,day,sun,solar,warm,space,hot),1);}
    let d=(p.y-.406)/.594;
    let world=vec2f((p.x-.5)*aspect*15.,-7.)/(d+.27);
    let fine=noise(world*vec2f(3,8)-vec2f(1.6,2)*t);
    let swell=noise(world*vec2f(.95,3.4)+vec2f(-.83,1.35)*t);
    let roll=sin(world.x*1.8+world.y*6.-t*2.1)+sin(world.y*8.+t*2.9);
    let slope=(.49*swell+.3*fine-.395+.064*roll)*(.84+.32*wind(p.x,t));
    let spread=smoothstep(0.,.21,d);
    let ray=vec2f(p.x+(fine-.5)*.032*spread/aspect,.406-d*.54+spread*slope*.23);
    let reflection=skyline(clamp(ray,vec2f(0),vec2f(1,.4059)),aspect,t,day,sun,solar,warm,space,hot);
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
    if space {
        let sea=mix(vec3f(.006,.004,.055),vec3f(.094,.021,.26),depth);
        c=mix(sea,reflection,.18+.65*exp(-d*3.));
        c+=vec3f(.04,.73,1.)*smoothstep(.12,.43,slope)*(.2+depth);
        c+=vec3f(.72,.17,.48)*exp(-abs((p.x-.5)*aspect+.17+slope*.42)*10.)*(.24+slope);
    }
    if hot {
        let crust=abs(depth+.28*swell-.64+.15*slope);
        let magma=exp(-crust*21.)+.42*smoothstep(.05,.37,slope);
        c=mix(vec3f(.079,.008,.021)+vec3f(1.35,.176,.005)*magma,reflection,.75*exp(-d*6.)+.09);
        c+=vec3f(.79,.14,.02)*exp(-abs((p.x-.5)*aspect-.08+slope*.46)*13.)*(.22+slope);
    }
    let pier=vec2f((p.x-.5)*aspect/min(aspect*.91,.72)/max(.1,.8+1.8*(p.y-.89))+.5,(p.y-.89)/.11);
    if space {
        if all(pier>vec2f(0)) && all(pier<vec2f(1)) {
            let tile=fract(pier*vec2f(6,2));
            c=vec3f(.046,.044,.15)*(.78+.4*tile.y);
            if tile.y<.057 || tile.x<.012 {c=vec3f(.009,.008,.036);}
            if pier.y<.04 || abs(abs(pier.x-.5)-.47)<.005 {c=vec3f(.12,.82,1.);}
        }
        if hot && pier.y>0. && pier.x>0. && pier.x<1. { c=c.zyx*vec3f(1.,.51,.38); }
        return vec4f(c,1.);
    }
    c=paint(c/mix(.24,1.,day),pier,vec2f(0,1900),vec2f(650,108))*mix(.24,1.,day);
    return vec4f(c,1.);
}
