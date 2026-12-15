// Wind travels along the shore. A blade is anchored at the root and
// bends quadratically towards its tip, with the flower moving with it.
fn seed(i:f32)->f32 {return fract(sin(i*34.73)*7315.371);}
fn sprite_shader(input:SpriteShaderInput)->vec4f {
    let p=input.local_uv;
    let aspect=abs(input.params.x);
    let space=input.params.x<0.;
    let t=abs(input.params.y);
    let hot=input.params.y<0.;
    let day=clamp(.53+sin((16.15+t*.1-6.)*.2617994)*2.8,0.,1.);
    // The run direction uses the otherwise idle halo channel during a fight.
    if input.params.z==0. && abs(input.params.w)>.9 {
        let dir=input.params.w;
        let point=vec2f((p.x-.5)*dir-.28,p.y-.53)*vec2f(min(1.6,aspect),1.);
        let radius=length(point);
        let chevron=abs(point.x+abs(point.y)-.011-.005*sin(t*11.));
        if abs(point.y)<.024 && chevron<.007 {return vec4f(1.,.74,.21,1.);}
        if radius<.045 {return vec4f(.006,.021,.058,.88);}
        if radius<.048 {return vec4f(1.,.78,.23,.98);}
    }
    let halo=(p-input.params.zw)*vec2f(clamp(aspect,.85,1.8),1.9);
    let radius=length(halo);
    if input.params.z>0. && radius<.13 {
        let angle=atan2(halo.y,halo.x);
        let rays=pow(abs(cos(3.*angle-t*2.)),12.);
        let edge=abs(radius-.08);
        let foam=abs(radius-.08*fract(t*.85));
        let alpha=.34*exp(-edge*58.)+.76*(1.-smoothstep(.001,.004,edge))+
            .45*(1.-smoothstep(.001,.004,foam))+.88*rays*exp(-edge*110.);
        return vec4f(vec3f(.27,1.,.94)+vec3f(.73,.1,.06)*rays,min(1.,alpha));
    }
    if space {
        let star=seed(floor(p.x*aspect*95.));
        let mote=vec2f(fract(p.x*aspect*95.)-.5,fract(p.y+t*.08+star)-.5);
        let glow=exp(-length(mote*vec2f(4.,390.)));
        if hot {return vec4f(1.,.61,.08,glow);}
        return vec4f(.2,.92,1.,glow*smoothstep(.45,.85,p.y));
    }

    let side=select(1.,-1.,p.x>.5);
    let x=min(p.x,1.-p.x)*aspect;
    let width=min(.24*aspect,.32);
    var c=vec4f(0);
    if p.y>.53 && x<width+.14 {
        for(var i=0;i<55;i++){
            let id=f32(i)+side*57.;
            let root=seed(id)*width;
            let length=(.09+.36*seed(id+5.3))*(1.-root/width*.91);
            let v=(1.-p.y)/length;
            if v>1.125 {continue;}
            let wind=.42+.43*sin(t*1.75-root*9.)+.19*sin(3.*t-root*17.)+.2*cos(t*.72+root*13.);
            let bend=(seed(id+4.7)-.5)*.61+side*.18*wind;
            let mid=root+bend*length*min(1.,v*v);
            let dist=x-mid;
            let size=(.002+.009*seed(id+1.5))*(1.-v*v);
            if abs(dist)<size {
                let leaf=mix(vec3f(.005,.025,.022),vec3f(.23,.29,.047),seed(id+2.7)*.85);
                c=vec4f(leaf*(.45+v*.6+step(size*.64,dist)*.58),1);
            }
            if i%6==2 && v>.8 && length>.14 {
                let petal=vec2f(dist,(v-.95)*length);
                let band=floor(petal.y*180.);
                if length2(petal,band)<.0065 {
                    c=vec4f(mix(vec3f(.34,.055,.16),vec3f(1.,.54,.54),seed(id+band)),1);
                }
            }
        }
    }
    return vec4f(c.rgb*mix(.16,1.,day),c.a);
}
fn length2(p:vec2f,band:f32)->f32 {
    return length(vec2f(p.x-.004*sin(band*3.),(fract(p.y*180.)-.5)*.012));
}
