// Plays The Mask of Xolotl with the real Z80 game code: breadth-first search over
// key presses, room after room, until every item is collected and every god is met.
#include "z80.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <deque>
#include <string>
#include <map>
#include <unordered_set>
#include <fstream>
#include <algorithm>
typedef unsigned char u8; typedef unsigned u32; using std::vector; using std::string;
static u8 rom[1<<19]; static size_t romsz;
struct cpu:public z80::z80_cpu<cpu>{
  typedef z80::z80_cpu<cpu> base; u8 ram[0x4000]; int bank=1; bool stop=false;
  u8 on_read(z80::fast_u16 a){ if(a<0x4000) return 0xc9; if(a<0x8000) return rom[a-0x4000]; if(a<0xc000) return rom[bank*0x4000+a-0x8000]; return ram[a-0xc000]; }
  void on_write(z80::fast_u16 a,z80::fast_u8 v){ if(a>=0xc000) ram[a-0xc000]=v; else if(a==0x7000) bank=v>>1; }
  z80::fast_u8 on_input(z80::fast_u16){ return 0; } void on_output(z80::fast_u16,z80::fast_u8){}
};
static cpu C; static std::map<string,int> S;
static int sym(const char*n){auto i=S.find(n);if(i==S.end()){printf("no symbol %s\n",n);exit(1);}return i->second;}
static u8& R(int a){return C.ram[a-0xc000];}
static void call(int a){ C.set_sp(0xf000); C.set_pc(a); R(0xf000)=0x00; R(0xf001)=0x00; long n=0;
  while(C.get_pc()!=0){ C.on_step(); if(++n>3000000){printf("runaway at %04x from %04x\n",(int)C.get_pc(),a);exit(2);} } }
static int GS,GE,room_,gev,ev,px,py,vy,pst,pgr,pmask,joy,joyp,keyp,tick_,masks,keys_,stones,gems,idols,rfl,items,mvon,gatest,pdir,force_,atk,noen,bon,life,lever,cut,coy;
struct Snap{u8 d[0x200+0x200];};
static int SZ;
static void save(Snap&s){memcpy(s.d,C.ram,0x200);memcpy(s.d+0x200,C.ram+GS-0xc000,GE-GS);}
static void load(const Snap&s){memcpy(C.ram,s.d,0x200);memcpy(C.ram+GS-0xc000,s.d+0x200,GE-GS);}
static vector<string> names;
static u32 progress(){ // collected things: room flags + globals
  u32 h=2166136261u; for(int i=0;i<64;i++)h=(h^R(rfl+i))*16777619u; h=(h^R(masks))*16777619u;h=(h^R(stones))*16777619u;h=(h^R(gems))*16777619u;h=(h^R(idols))*16777619u; return h;}
static bool bossroom(){return names[R(room_)][1]=='Z';}
static void enter(){ // room_enter + room_load without drawing
  int e=sym("ent_x"); R(e)=R(px+1);R(sym("safe_x"))=R(px+1);R(sym("ent_y"))=R(py+1);R(sym("safe_y"))=R(py+1);R(sym("ent_st"))=R(pst);R(sym("ent_mask"))=R(pmask);
  call(sym("room_data"));
  if(bossroom()&&R(bon)){ R(bon)=0; R(items)=106;R(items+1)=0x98;R(items+2)=0xff;R(items+3)=0; }
}
static void cell(int c){R(px)=0;R(px+1)=(c&15)<<4;R(py)=0;R(py+1)=(c&0xf0)-8;R(vy)=0;R(vy+1)=0;}
// 0 fine, 1 dead end, 2 ending
static int event(){ int e=R(gev); if(!e)return 0; R(gev)=0;
  switch(e){
   case 1: R(room_)=R(ev);R(px+1)=R(ev+1);R(py+1)=R(ev+2);R(px)=0;R(py)=0;R(force_)=0;R(atk)=0;enter();return 0;
   case 3: R(room_)=R(ev);cell(R(ev+1));R(pst)=0;enter();return 0;
   case 4: case 8: return 0;
   case 7: { int w=R(sym("r_world")); R(stones)|=1<<w; if(w==4)return 2; R(room_)=sym("HUB_ROOM");cell(sym("HUB_CELL"));R(pst)=0;enter();return 0; }
   default: return 1; } }
struct Node{Snap s;int parent;u8 act,key;u8 held;};
static u8 ACT[]={0,8,4,16,24,20,1,2,10,6,9,5,32};
struct Key{unsigned long long a,b;bool operator==(const Key&o)const{return a==o.a&&b==o.b;}};
struct KH{size_t operator()(const Key&k)const{return k.a*0x9E3779B97F4A7C15ull^k.b*0xC2B2AE3D27D4EB4Full;}};
static int Q=2;
static Key key(int held){ Key k; signed char v=R(vy+1); int vb=v<-2?0:v<0?1:v<1?2:v<3?3:4;
  k.a=R(room_)|(unsigned long long)(R(px+1)>>Q)<<8|(unsigned long long)(R(py+1)>>Q)<<16|(unsigned long long)vb<<24|(unsigned long long)R(pst)<<28|(unsigned long long)R(pmask)<<32|(unsigned long long)R(pgr)<<36|(unsigned long long)((held>>4)&1)<<37|(unsigned long long)R(gatest)<<38|(unsigned long long)(R(mvon)!=0)<<39|(unsigned long long)R(lever)<<40|(unsigned long long)(R(force_)!=0)<<41|(unsigned long long)(R(sym("p_push"))&15)<<42|(unsigned long long)((R(atk)+7)>>3)<<59|(R(mvon)?(unsigned long long)(R(sym("mv_pos"))>>1&15)<<46|(unsigned long long)R(sym("mv_to"))<<50:0);
  unsigned long long h=1469598103934665603ull; for(int i=0;i<176;i++){int c=R(0xc000+i);if(c==22||c==19)h=(h^(i*3+(c==19)))*1099511628211ull;} k.b=h; return k; }
static void tickonce(int held,int prev,int kp){R(joy)=held;R(joyp)=held&~prev;R(keyp)=kp;call(sym("game_logic"));}
struct Step{u8 held,key;};
static int p_push_(){return sym("p_push");}
static int r_ex(int i){return sym("r_exits")+i;}
static vector<Step> path; // per chunk of 4 ticks
int main(int c,char**v){
  FILE*f=fopen("build/xolotl.rom","rb");romsz=fread(rom,1,sizeof rom,f);fclose(f);
  std::ifstream sf("build/xolotl.sym");string line;while(getline(sf,line)){char n[100];unsigned a;if(sscanf(line.c_str(),"%99[^:]: EQU 0x%x",n,&a)==2)S[n]=a;}
  std::ifstream rf("build/rooms.json");string js((std::istreambuf_iterator<char>(rf)),{});size_t p=js.find('['),e=js.find(']');
  for(size_t i=p;i<e;){size_t a=js.find('"',i);if(a>e||a==string::npos)break;size_t b=js.find('"',a+1);names.push_back(js.substr(a+1,b-a-1));i=b+1;}
  auto ret=[&](const char*n){rom[sym(n)-0x4000]=0xc9;};ret("hud_update");ret("anim_update");ret("vq_add");ret("sfx");ret("draw_gates");ret("dyn_cell");
  GS=sym("GSTART");GE=sym("GEND");room_=sym("room");gev=sym("gevent");ev=sym("evarg");px=sym("px");py=sym("py");vy=sym("p_vy");pst=sym("p_state");pgr=sym("p_ground");pmask=sym("p_mask");joy=sym("joy");joyp=sym("joyp");keyp=sym("keyp");tick_=sym("tick");masks=sym("masks");keys_=sym("keys");stones=sym("stones");gems=sym("gems");idols=sym("idols");rfl=sym("rflags");items=sym("items");mvon=sym("mv_on");gatest=sym("gatest");pdir=sym("p_dir");force_=sym("p_force");atk=sym("p_atk");noen=sym("noenemy");bon=sym("b_on");life=sym("life");lever=sym("lever");cut=sym("p_cut");coy=sym("p_coy");
  memset(C.ram,0,sizeof C.ram);R(noen)=1;R(life)=10;R(sym("maxlife"))=10;R(sym("lives"))=3;R(sym("nextlife"))=0x99;
  R(room_)=sym("START_ROOM");cell(sym("START_CELL"));enter();
  if(getenv("FUZZ")){ // random play: a restart after a pit must always be on safe ground
    ret("vq_add");srand(atoi(getenv("FUZZ")));std::map<string,int> bad;long hz=0;
    for(int it=0;it<6000;it++){memset(&R(rfl),0,64);R(masks)=15;R(room_)=rand()%names.size();R(noen)=1;R(life)=250;R(sym("maxlife"))=250;R(sym("cheat"))=0;R(gev)=0;
      call(sym("room_data"));vector<int> st;for(int i=0;i<160;i++)if(!(R(0xc000+i)&16)&&(R(0xc000+i+16)==16)&&(i<16||!(R(0xc000+i-16)&16)))st.push_back(i);if(st.empty())continue;
      cell(st[rand()%st.size()]);R(pst)=0;R(pmask)=rand()%5;enter();int held=0,prev=0;
      for(int k=0;k<1500;k++){if(rand()%14==0){static int H[]={8,4,24,20,16,24,20,8,4,2,10,6,1,0};held=H[rand()%14];}
        int kp=rand()%90==0?1<<(1+rand()%4):0;tickonce(held,prev,kp);prev=held;
        int g=R(gev);if(!g)continue;
        if(g==5){hz++;R(gev)=0;int hx=R(px+1),hy=R(py+1);call(sym("ev_hazard"));R(gev)=0;R(life)=250;Snap q;save(q);int sx=R(px+1),sy=R(py+1);int m=R(pmask);
          for(int z=0;z<200;z++){tickonce(0,0,0);if(R(gev)==5){char b[200];sprintf(b,"%s fell at %d,%d restart %d,%d mask %d",names[R(room_)].c_str(),hx,hy,sx,sy,m);bad[b]++;break;}if(R(gev))break;}
          load(q);R(gev)=0;if(bad.size()>12)break;}
        else if(g==7||bossroom()&&g!=1){R(gev)=0;break;} else event();}
      if(bad.size()>12)break;}
    printf("falls %ld\n",hz);for(auto&b:bad)printf("BAD %s (%d)\n",b.first.c_str(),b.second);return 0;}
  if(getenv("ENEM")){ // how do the walkers of every room behave?
    static const char*T[]={"","skeleton","bat","viper","warrior","ghost","eagle","spider","fire"};int E=sym("enemies");
    for(size_t i=0;i<names.size();i++)for(int side=0;side<2;side++){memset(&R(rfl),0,64);R(room_)=i;R(noen)=0;R(sym("cheat"))=1;R(px+1)=side?230:10;R(py+1)=136;R(sym("p_inv"))=0;call(sym("room_data"));
      for(int e=0;e<5;e++){int t=R(E+e*16);if(t!=1&&t!=3&&t!=4)continue;int x0=R(E+e*16+2),y=R(E+e*16+4)+(t==3?16:24);int lo=255,hi=0;
        Snap s0;save(s0);for(int k=0;k<1800;k++){R(tick_)++;call(sym("enemies_update"));int x=R(E+e*16+2);lo=std::min(lo,x);hi=std::max(hi,x);}load(s0);
        int f=y>>4;string w;if(hi-lo<24)w+=" STUCK";
        for(int d=-2;d<=2;d++){int cx=0;(void)cx;}
        int cl=R(0xc000+f*16+((x0+8)>>4));if(!(cl&16)&&cl!=1&&cl!=2)w+=" NO-FLOOR";
        // closest distance to spikes or water in its own floor row
        for(int q=0;q<16;q++){int k=R(0xc000+f*16+q);if(k==3||k==4){if(hi+16<=q*16+8&&q*16-(hi+16)<20)w+=" pit-right";if(lo>=q*16+8&&lo-(q*16+16)<20)w+=" pit-left";}}
        if(x0<56&&R(r_ex(2))!=255&&!(R(0xc000+(f-1)*16)&16))w+=" at-west-entry";if(x0>184&&R(r_ex(3))!=255&&!(R(0xc000+(f-1)*16+15)&16))w+=" at-east-entry";
        for(int q=0;q<R(sym("ndoor"));q++){int dc=R(sym("doors")+q*4);if((dc>>4)==f-1&&abs((dc&15)*16+8-x0)<48)w+=" at-door";}
        printf("%s side%d %-8s start %3d walks %3d-%3d%s\n",names[i].c_str(),side,T[t],x0,lo,hi,w.c_str());}}
    return 0;}
  if(c>3){for(size_t i=0;i<names.size();i++)if(names[i]==v[1])R(room_)=i;cell(atoi(v[2]));R(masks)=atoi(v[3]);if(getenv("STONES"))R(stones)=atoi(getenv("STONES"));if(getenv("KEYS"))R(keys_)=atoi(getenv("KEYS"));enter();if(getenv("NOIT")){for(int i=0;i<64;i++)if(names[i<(int)names.size()?i:0]!="1C0")R(rfl+i)=0xff;call(sym("room_data"));}else if(getenv("ONLY"))for(int i=0;i<64;i++)if(i!=R(room_)&&names[i<names.size()?i:0]!=(getenv("ALSO")?getenv("ALSO"):""))R(rfl+i)=0xff;}
  // optional start: masks and room for testing
  if(c>4){int prev=0;for(char*q=v[4];*q;){int h=strtol(q,&q,10);if(*q=='x')q++;int n=strtol(q,&q,10);if(*q==',')q++;for(int i=0;i<n;i++){for(int t=0;t<4;t++){tickonce(h,prev,0);prev=h;if(R(gev))printf("event %d\n",event());}}printf("h%d n%d: %s x%d y%d st%d mv%d gate%d want%d push%d\n",h,n,names[R(room_)].c_str(),R(px+1),R(py+1),R(pst),R(mvon),R(gatest),R(sym("gatewant")),R(sym("p_push")));for(int y=0;y<11;y++){for(int x=0;x<16;x++)printf("%02x ",R(0xc000+y*16+x));puts("");}}return 0;}
  int held0=0;vector<bool> seen(names.size());int only=getenv("ONLY")?R(room_):-1;int total=0;long tn=0;
  std::ofstream out("build/path.txt");
  int epoch=0;bool done=false;
  while(!done){
    vector<Node> N;N.reserve(400000);Node n0;save(n0.s);n0.parent=-1;n0.act=0;n0.key=0;n0.held=held0;N.push_back(n0);
    std::unordered_set<Key,KH> vis;u32 pg=progress();int found=-1;bool end=false;int k0=R(keys_);
    size_t qi=0;
    for(;qi<N.size()&&found<0&&N.size()<4000000;qi++){
      Node cur=N[qi]; load(cur.s); bool gr=R(pgr); int own=R(masks);bool mv=R(mvon);
      int na=sizeof ACT; int tot=na+(gr||1?5:0);
      for(int a=0;a<tot&&found<0;a++){
        load(cur.s); u8 act=0,kp=0; if(a<na)act=ACT[a];else{ int m=a-na; if(m==R(pmask))continue; if(!gr&&!R(pst))continue; if(m==0){ if(!R(pmask))continue; kp=1<<R(pmask);} else {if(!(own>>(m-1)&1))continue;kp=1<<m;} act=cur.held; }
        if(mv&&a!=0&&a!=1&&a!=2)continue;
        if(act==32){bool l=false;for(int i=0;i<176;i++){int c=R(0xc000+i);if(c==10||c==19)l=true;}if(!l)continue;}
        int prev=cur.held;bool bad=false;int rm=R(room_);
        for(int t=0;t<4;t++){ tickonce(act,prev,t==0?kp:0);prev=act; if(R(gev)){int r=event();if(r==1){bad=true;break;}if(r==2){end=true;} if(end)break;
            // after an event the remaining ticks of the chunk are played with no keys
          } tn++; }
        if(!bad&&getenv("LEAVE")&&R(room_)!=only&&!bossroom()){puts("LEFT");return 0;}
        if(bad||(only>=0&&R(room_)!=only&&names[R(room_)]!=(getenv("ALSO")?getenv("ALSO"):"")))continue;
        if(!seen[R(room_)]){seen[R(room_)]=true;}
        u32 np=progress(); bool isnew=(np!=pg);
        Key k=key(act); if(!isnew&&!end&&!vis.insert(k).second)continue;
        Node n;save(n.s);n.parent=qi;n.act=act;n.key=kp;n.held=act;N.push_back(n);
        if(isnew||end)found=N.size()-1;
      }
    }
    if(found<0&&getenv("SURF")){static bool g[11][16];for(auto&n:N){load(n.s);if(R(pgr)&&R(room_)==only){int r=(R(py+1)+24)>>4;if(r<11){g[r][(R(px+1)+3)>>4]=1;int q=R(px+1)+12;g[r][(q>255?255:q)>>4]=1;}}}printf("SURF");for(int y=0;y<11;y++)for(int x=0;x<16;x++)if(g[y][x])printf(" %d,%d",y,x);puts("");}
    if(found<0&&getenv("TRACE")){load(N[0].s);int prev=0;for(int i=0;i<40;i++){for(int t=0;t<4;t++){tickonce(4,prev,0);prev=4;if(R(gev))event();}Key k=key(4);int hit=-1;for(size_t q=0;q<N.size();q++){load(N[q].s);if(key(N[q].held)==k){hit=q;break;}}
      // reload the trace position
      load(N[0].s);int p2=0;for(int z=0;z<=i;z++)for(int t=0;t<4;t++){tickonce(4,p2,0);p2=4;if(R(gev))event();}
      printf("trace %d %s x%d.%d push%d atk%d mv%d vis%d node%d",i,names[R(room_)].c_str(),R(px+1),R(px),R(p_push_()),R(atk),R(mvon),(int)vis.count(k),hit);
      if(hit>=0){Snap me;save(me);load(N[hit].s);printf("  [x%d.%d push%d atk%d coy%d]",R(px+1),R(px),R(p_push_()),R(atk),R(coy));load(me);}puts("");}}
    if(found<0&&getenv("DIST")){for(auto&n:N){load(n.s);if(names[R(room_)]=="1C0"&&R(px+1)==174&&R(py+1)==72&&R(pmask)==1){for(int t=0;t<10;t++){tickonce(4,4,0);printf("sim x%d.%d y%d push%d mv%d gev%d cls%d ground%d noen%d\n",R(px+1),R(px),R(py+1),R(p_push_()),R(mvon),R(gev),R(sym("hitcls")),R(pgr),R(noen));}break;}}for(auto&n:N){load(n.s);if(names[R(room_)]=="1C0"&&R(py+1)==72&&R(pgr)&&R(0xc05a)==22)printf("n x%d push%d atk%d mask%d held%d act%d key%d par%d gr%d st%d force%d noen%d plate%d anim%d hit%d\n",R(px+1),R(p_push_()),R(atk),R(pmask),n.held,n.act,n.key,n.parent,R(pgr),R(pst),R(force_),R(noen),R(sym("nplate")),R(sym("p_anim")),R(sym("hitcls")));}}
    if(found<0){std::map<string,int> bl;for(auto&n:N){load(n.s);char b[99];sprintf(b,"%s mv%d g%d:",names[R(room_)].c_str(),R(mvon)!=0,R(gatest));string q=b;for(int i=0;i<176;i++)if(R(0xc000+i)==22){sprintf(b," %02x",i);q+=b;}bl[q]++;}for(auto&q:bl)printf("blk %s = %d\n",q.first.c_str(),q.second);std::map<int,std::pair<int,int>> mm;for(auto&n:N){load(n.s);auto&q=mm[R(room_)*256+(R(py+1)&0xf8)];int x=R(px+1);if(!q.second)q={x,x};q.first=std::min(q.first,x);q.second=std::max(q.second,x);}for(auto&q:mm)printf("%s y%d: x %d..%d\n",names[q.first>>8].c_str(),q.first&255,q.second.first,q.second.second);for(auto&n:N){load(n.s);if(getenv("ROOM")&&names[R(room_)]==getenv("ROOM")){printf("flags %02x\n",R(rfl+R(room_)));for(int y=0;y<11;y++){for(int x=0;x<16;x++)printf("%02x ",R(0xc000+y*16+x));puts("");}break;}}
    printf("STUCK after %d pickups: explored %zu states\n",epoch,N.size());break;}
    vector<Step> pp;for(int i=found;N[i].parent>=0;i=N[i].parent)pp.push_back({N[i].act,N[i].key});std::reverse(pp.begin(),pp.end());
    for(int i=0;i<(int)pp.size();i++)out<<(int)pp[i].held<<" "<<(int)pp[i].key<<"\n";out.flush();
    load(N[found].s);held0=N[found].held;total+=pp.size();epoch++;
    printf("%3d %-4s x%3d y%3d keys %d masks %x stones %x gems %x idols %x  states %zu  t=%ds\n",epoch,names[R(room_)].c_str(),R(px+1),R(py+1),R(keys_),R(masks),R(stones),R(gems),R(idols),N.size(),total*4/60);fflush(stdout);
    if(end){printf("ENDING REACHED, play time %d s\n",total*4/60);done=true;}
  }
  printf("rooms never entered:");for(size_t i=0;i<names.size();i++)if(!seen[i])printf(" %s",names[i].c_str());printf("\n");
  // what is left?
  for(size_t i=0;i<names.size();i++){int p0=2*0x4000;int a=rom[p0+i*2]|rom[p0+i*2+1]<<8;u8*b=rom+p0+a-0x8000+182;while(*b!=0xff){if((b[0]>=0x20&&b[0]<0x40)||b[0]==0x60)if(!(R(rfl+i)>>b[2]&1))printf("not taken: room %s type %02x cell %02x\n",names[i].c_str(),b[0],b[1]);b+=4;}}
  printf("ticks %ld\n",tn);
}
