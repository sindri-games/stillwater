// Wind travels along the shore. A blade is anchored at the root and
// bends quadratically towards its tip, with the flower moving with it.
fn seed(i:f32)->f32 {return fract(sin(i*34.73)*7315.371);}
fn sprite_shader(input:SpriteShaderInput)->vec4f {
    let p=input.local_uv;
    let aspect=input.params.x;
    let t=input.params.y;
    let day=input.params.z;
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
