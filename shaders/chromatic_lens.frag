#version 460 core
#include <flutter/runtime_effect.glsl>
precision highp float;
uniform vec2 uSize;
uniform vec2 uOffset;
uniform float uPhase;
out vec4 fragColor;

float saturate(float x) { return clamp(x,0.0,1.0); }
vec3 background(vec2 p) {
  float a = sin(p.x*18.0 + sin(p.y*8.0)*2.5);
  float b = sin(p.y*19.0 + cos(p.x*7.0)*2.6);
  float wave = pow(0.5+0.5*sin(12.0*length(p) + 2.3*sin(4.0*atan(p.y,p.x+0.00001))),4.0);
  float grid = smoothstep(.77,.98,a)*.28 + smoothstep(.82,1.0,b)*.18;
  vec3 base = vec3(.035,.048,.093) + vec3(.12,.075,.24)*(1.0-saturate(length(p)*.7));
  base += vec3(.10,.26,.43)*grid + vec3(.29,.16,.52)*wave*.23;
  return base;
}
void main(){
  vec2 f=FlutterFragCoord().xy;
  float scale=min(uSize.x,uSize.y);
  vec2 p=(f-uSize*.5)/scale;
  vec2 q=p-uOffset;
  float angle=atan(q.y,q.x+0.00001);
  float mag=length(uOffset);
  float deform=1.0 + .65*mag*cos(angle-atan(uOffset.y,uOffset.x+0.00001)-3.14159) + .045*sin(angle*3.0 + uPhase*14.0)*(1.0-uPhase);
  float r=length(q)/(0.28*deform);
  vec3 outside=background(p);
  float inner=1.0-smoothstep(.975,1.01,r);
  float sphere=sqrt(max(0.0,1.0-min(1.0,r*r)));
  vec2 warp=q*(.44+.77*r*r) + uOffset*.68;
  float edge=pow(saturate(r),4.0);
  vec3 low=background(warp + vec2(.012*edge,0.0));
  vec3 mid=background(warp);
  vec3 hi=background(warp - vec2(.015*edge,0.0));
  vec3 refracted=vec3(low.r,mid.g,hi.b)*1.35;
  float spec=pow(max(0.0,dot(normalize(vec3(q/(.28*deform),sphere)),normalize(vec3(-.48,-.7,1.0)))),18.0);
  vec3 tint=mix(vec3(.24,.57,.8),vec3(.55,.29,.95),saturate(q.y*2.2+.45));
  vec3 glass=refracted + tint*(.16+sphere*.10) + vec3(.9,.97,1.0)*spec*.24;
  glass+=mix(vec3(.25,.85,1.0),vec3(.75,.36,1.0),.5+.5*sin(angle+1.6))*edge*.25;
  float rim=exp(-pow((r-.975)*45.0,2.0));
  glass+=vec3(.6,.8,1.0)*rim*.39;
  float halo=exp(-max(0.0,r-1.0)*6.5)*.14;
  float ring=exp(-pow((r-(1.0+uPhase*1.45))*34.0,2.0))*(1.0-uPhase)*.6;
  vec3 col=mix(outside,glass/(vec3(1.0)+glass*.42),inner)+vec3(.22,.37,.8)*halo+vec3(.38,.75,1.0)*ring;
  float border=1.0-smoothstep(.44,.75,length(p));
  col=mix(vec3(.035,.044,.08),col,border);
  fragColor=vec4(clamp(col,0.0,1.0),1.0);
}
