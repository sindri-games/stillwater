// Fishing tackle drawn in viewport-height units. Z is the cast arc,
// positive during flight and negative for a hooked fish pulling the rod.
fn ring(p:vec2f,r:f32,width:f32)->f32{
    return 1.-smoothstep(width,width+.0015,abs(length(p)-r));
}
fn sprite_shader(input:SpriteShaderInput)->vec4f{
    let aspect=abs(input.params.w);
    let titan=input.params.w<0.;
    let p=input.local_uv*vec2f(aspect,1.);
    let t=input.time;
    let action=input.params.z;
    let idle=action < -2.;
    let pull=select(max(0.,-action),0.,idle);
    let flight=clamp(action-1.,0.,1.);
    let arc=4.*flight*(1.-flight);
    let shore=vec2f(input.params.x*aspect,input.params.y);
    let floatPos=shore-vec2f(0.,arc*.23+.003*sin(4.*t));
    let x0=aspect*.50+min(.36,.38*aspect);
    let tip=vec2f(.56*aspect+.016*sin(1.37*t)+arc*.14,.386+.008*sin(t*1.83)+pull*.17-arc*.24);
    var c=vec4f(0);
    // Project from the water plane. Keep a minimum size for distant bites.
    let projected=clamp(.44+2.15*(shore.y-.406),.48,1.32);
    let scale=select(projected,mix(1.32,projected,flight),idle || action>0.);
    let delta=(p-shore)/scale;
    // A swimming silhouette beneath the float marks every fifth catch.
    if titan && input.local_uv.y>.406 {
        let v=delta-vec2f(.023*sin(t*4.),.036);
        let swim=sin(v.x*23.-t*8.);
        let y=v.y+.014*swim*smoothstep(-.04,.19,v.x);
        let body=length(vec2f(v.x*6.8,y*25.));
        let tail=abs(y)-.46*(v.x-.12);
        let fin=abs(y)-.062+abs(v.x-.033)*.55;
        let shape=min((body-1.)*.04,min(fin,max(tail,v.x-.224+abs(y)*.36)));
        let eye=length(vec2f(v.x+.105,abs(y)-.012));
        let glow=exp(-eye*190.);
        c=vec4f(vec3f(.012,.015,.054)+glow*vec3f(2.,.59,.04),.68*(1.-smoothstep(-.002,.006,shape)));
    }
    // Concentric surface waves and beads of spray.
    for(var i=0;i<3;i++){
        let age=fract(t*(.55+pull)+f32(i)/3.);
        let r=.015+(.06+pull*.064)*age;
        let a=ring(delta*vec2f(1,3.9),r,.0012)*(1.-age);
        if arc<.04 && a>c.a { c=vec4f(.62,.96,.97,a*.78); }
    }
    if idle {
        let a=ring(delta*vec2f(1,2.9),.029,.0018);
        if a>c.a {c=vec4f(1,.85,.42,a);}
        if length(delta)<.0045 {c=vec4f(1,.85,.39,1);}
    }
    let ball=select(floatPos,tip+vec2f(-.018+.009*sin(t*1.8),.145),idle);
    let line=ball-tip;
    let along=clamp(dot(p-tip,line)/max(.0001,dot(line,line)),0.,1.);
    let string=tip+line*along+vec2f(-.004*(1.-pull)*sin(along*3.14159),0.);
    if length(p-string)<.00105 {c=vec4f(1,.93,.69,.84);}
    let local=(p-ball)/scale;
    if abs(local.x)<.0021 && local.y>-.04 && local.y<.004 {c=vec4f(.98,.087,.023,1);}
    if length(local)<.016 {
        c=vec4f(select(vec3f(.98,.045,.013),vec3f(.98,.92,.69),local.y>0.)*(.72-local.x*16.),1.);
        if length(local+vec2f(.005,.007))<.003 {c=vec4f(1,1,.88,1);}
    }
    if pull>.01 {
        for(var i=0;i<12;i++){
            let f=f32(i);
            let a=fract(t*1.9+f*.33);
            let offset=vec2f(sin(f*19.)*a*.092,-a*(1.-a)*(.13+.18*pull));
            if length(delta-offset)<.003*(1.-a){c=vec4f(.86,.96,1,.8);}
        }
    }
    // A tapered rod bends at the tip. Brass ferrules and line guides
    // follow the same curve under load.
    let u=(p.y-tip.y)/(1.06-tip.y);
    if u>=0. && u<=1. {
        let root=mix(tip.x,x0,u);
        let dx=p.x-root-(.045+pull*.085)*u*(1.-u)*3.;
        let radius=.0027+.011*u*u;
        let band=fract(u*5.+.965);
        if abs(dx)<radius+.0015 {
            var wood=mix(vec3f(.13,.024,.01),vec3f(.61,.205,.032),smoothstep(-1.,.3,dx/radius));
            if u>.78 {wood=vec3f(.51,.245,.079)*(.84+.16*sin(u*350.));}
            if band<.049 {wood=vec3f(.96,.53,.13);}
            if abs(dx)>radius {wood=vec3f(.024,.016,.013);}
            c=vec4f(wood,1);
        }
        let guide=ring(vec2f(dx+radius+.005,(band-.065)*.13),.005+u*.003,.0014);
        if u<.78 && guide>.2 {c=vec4f(.07,.057,.033,guide);}
        if abs(dx+radius+.006)<.00074 && u<.78 {c=vec4f(.96,.89,.68,.66);}
    }
    return c;
}
