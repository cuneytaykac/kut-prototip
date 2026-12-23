// PNG kareleri -> H.264 mp4 (Windows'un kendi Media Foundation kodlayıcısı; kurulum gerekmez). Renk: BT.709, sınırlı aralık.
// Derle: csc /unsafe /platform:x64 /r:System.Drawing.dll /out:<geçici>\mp4yaz.exe mp4yaz.cs
// yaz: mp4yaz.exe yaz <kareler\k_{0:0000}.png> <adet> <fps> <mbit> <cikti.mp4>      oku: mp4yaz.exe oku <video.mp4> <kareno> <cikti.png>
using System;using System.Drawing;using System.Drawing.Imaging;using System.Runtime.InteropServices;
unsafe class P{
 [DllImport("mfplat.dll")]static extern int MFStartup(int v,int f);
 [DllImport("mfplat.dll")]static extern int MFShutdown();
 [DllImport("mfplat.dll")]static extern int MFCreateMediaType(out IntPtr t);
 [DllImport("mfplat.dll")]static extern int MFCreateSample(out IntPtr s);
 [DllImport("mfplat.dll")]static extern int MFCreateMemoryBuffer(int n,out IntPtr b);
 [DllImport("mfreadwrite.dll",CharSet=CharSet.Unicode)]static extern int MFCreateSinkWriterFromURL(string u,IntPtr bs,IntPtr at,out IntPtr w);
 [DllImport("mfreadwrite.dll",CharSet=CharSet.Unicode)]static extern int MFCreateSourceReaderFromURL(string u,IntPtr at,out IntPtr r);
 delegate int U32(IntPtr o,ref Guid k,int v);delegate int U64(IntPtr o,ref Guid k,long v);delegate int GU(IntPtr o,ref Guid k,ref Guid v);delegate int GL(IntPtr o,ref Guid k,out long v);
 delegate int L1(IntPtr o,long v);delegate int I1(IntPtr o,int v);delegate int P1(IntPtr o,IntPtr v);delegate int N0(IntPtr o);
 delegate int ADD(IntPtr o,IntPtr t,out int i);delegate int IPP(IntPtr o,int i,IntPtr a,IntPtr b);delegate int IP(IntPtr o,int i,IntPtr a);delegate int LOCK(IntPtr o,out IntPtr p,out int m,out int c);
 delegate int READ(IntPtr o,int s,int f,out int ai,out int fl,out long ts,out IntPtr smp);delegate int OUT(IntPtr o,out IntPtr b);delegate int GT(IntPtr o,int i,out IntPtr t);
 static T F<T>(IntPtr o,int slot){return (T)(object)Marshal.GetDelegateForFunctionPointer(Marshal.ReadIntPtr(Marshal.ReadIntPtr(o),slot*IntPtr.Size),typeof(T));}
 static void C(int hr,string s){if(hr<0)throw new Exception(s+" 0x"+hr.ToString("X8"));}
 static Guid G(string s){return new Guid(s);}static Guid FCC(uint c){return new Guid((int)c,0,0x10,0x80,0,0,0xAA,0,0x38,0x9B,0x71);}
 static Guid MAJ=G("48eba18e-f8c9-4687-bf11-0a74c9f96a8f"),SUB=G("f7e34c9a-42e8-4714-b74b-cb29d72c35e5"),BIT=G("20332624-fb0d-4d9e-bd0d-cbf6786c102e"),INT=G("e2724bb8-e676-4806-b4b2-a8d6efb44ccd"),SIZ=G("1652c33d-d6b2-4012-b834-72030849a37d"),RAT=G("c459a2e8-3d2c-4e44-b132-fee5156c7bb0"),PAR=G("c6376a1e-8d0a-4027-be45-6d9a0ad39bb6"),PRO=G("ad76a80b-2d5c-4e0b-b375-64e520137036"),MAT=G("3e23d450-2c75-4d25-a00e-b91670d12327"),RNG=G("c21b8ee5-b956-4071-8daf-325edf5cab11"),TRF=G("5fb0fce9-be5c-4935-a811-ec838f8eed93"),PRI=G("dbfbe4d7-0740-4ee0-8192-850ab0e21935");
 static void u32(IntPtr t,Guid k,int v){C(F<U32>(t,21)(t,ref k,v),"u32");}static void u64(IntPtr t,Guid k,int a,int b){C(F<U64>(t,22)(t,ref k,((long)a<<32)|(uint)b),"u64");}static void gu(IntPtr t,Guid k,Guid v){C(F<GU>(t,24)(t,ref k,ref v),"guid");}
 static IntPtr tip(Guid sub,int w,int h,int fps){IntPtr t;C(MFCreateMediaType(out t),"tip");gu(t,MAJ,FCC(0x73646976));gu(t,SUB,sub);u32(t,INT,2);u64(t,SIZ,w,h);u64(t,RAT,fps,1);u64(t,PAR,1,1);u32(t,MAT,1);u32(t,RNG,2);u32(t,TRF,5);u32(t,PRI,2);return t;}
 static byte K(double v){return (byte)(v<0?0:v>255?255:v+.5);}
 static void nv12(Bitmap b,byte* o,int w,int h){BitmapData d=b.LockBits(new Rectangle(0,0,w,h),ImageLockMode.ReadOnly,PixelFormat.Format32bppRgb);byte* uv=o+w*h;for(int y=0;y<h;y++){byte* s=(byte*)d.Scan0+y*d.Stride;for(int x=0;x<w;x++)o[y*w+x]=K(16+.18259*s[x*4+2]+.61423*s[x*4+1]+.06201*s[x*4]);}
  for(int y=0;y<h/2;y++)for(int x=0;x<w/2;x++){byte* s=(byte*)d.Scan0+y*2*d.Stride+x*8,q=s+d.Stride;double r=(s[2]+s[6]+q[2]+q[6])*.25,g=(s[1]+s[5]+q[1]+q[5])*.25,l=(s[0]+s[4]+q[0]+q[4])*.25;uv[y*w+x*2]=K(128-.10064*r-.33857*g+.43922*l);uv[y*w+x*2+1]=K(128+.43922*r-.39894*g-.04027*l);}b.UnlockBits(d);}
 static int Main(string[] a){C(MFStartup(0x20070,0),"MFStartup");try{if(a[0]=="yaz")yaz(a[1],int.Parse(a[2]),int.Parse(a[3]),int.Parse(a[4]),a[5]);else oku(a[1],int.Parse(a[2]),a[3]);return 0;}catch(Exception e){Console.WriteLine("HATA "+e.Message);return 1;}finally{MFShutdown();}}
 static void yaz(string kalip,int n,int fps,int mb,string cik){int w,h;using(Bitmap b=new Bitmap(string.Format(kalip,0))){w=b.Width;h=b.Height;}
  IntPtr sw;C(MFCreateSinkWriterFromURL(cik,IntPtr.Zero,IntPtr.Zero,out sw),"SinkWriter");IntPtr o=tip(FCC(0x34363248),w,h,fps);u32(o,BIT,mb*1000000);u32(o,PRO,100);int si;C(F<ADD>(sw,3)(sw,o,out si),"AddStream");IntPtr g=tip(FCC(0x3231564e),w,h,fps);C(F<IPP>(sw,4)(sw,si,g,IntPtr.Zero),"SetInput");C(F<N0>(sw,5)(sw),"Begin");
  long du=10000000L/fps;int N=w*h*3/2;for(int i=0;i<n;i++){IntPtr mbf,s,p;int m,c;C(MFCreateMemoryBuffer(N,out mbf),"buf");C(F<LOCK>(mbf,3)(mbf,out p,out m,out c),"lock");using(Bitmap b=new Bitmap(string.Format(kalip,i)))nv12(b,(byte*)p,w,h);F<N0>(mbf,4)(mbf);C(F<I1>(mbf,6)(mbf,N),"len");C(MFCreateSample(out s),"smp");C(F<P1>(s,42)(s,mbf),"add");C(F<L1>(s,36)(s,i*10000000L/fps),"t");C(F<L1>(s,38)(s,du),"d");C(F<IP>(sw,6)(sw,si,s),"Write");Marshal.Release(s);Marshal.Release(mbf);}
  C(F<N0>(sw,11)(sw),"Finalize");Marshal.Release(sw);Console.WriteLine(cik+" "+w+"x"+h+" "+n+" kare");}
 static void oku(string v,int no,string cik){IntPtr r,t,q;C(MFCreateSourceReaderFromURL(v,IntPtr.Zero,out r),"Reader");int VS=unchecked((int)0xFFFFFFFC);C(MFCreateMediaType(out t),"t");gu(t,MAJ,FCC(0x73646976));gu(t,SUB,FCC(0x3231564e));C(F<IPP>(r,7)(r,VS,IntPtr.Zero,t),"SetCur");C(F<GT>(r,6)(r,VS,out q),"GetCur");long z;Guid k=SIZ;C(F<GL>(q,8)(q,ref k,out z),"siz");int w=(int)(z>>32),h=(int)(z&0xffffffff);k=RAT;long f;F<GL>(q,8)(q,ref k,out f);
  int n=0;long son=0;while(true){int ai,fl;long ts;IntPtr s;C(F<READ>(r,9)(r,VS,0,out ai,out fl,out ts,out s),"Read");if((fl&2)!=0)break;if(s==IntPtr.Zero)continue;son=ts;if(n==no){IntPtr b,p;int m,c;C(F<OUT>(s,41)(s,out b),"cont");C(F<LOCK>(b,3)(b,out p,out m,out c),"lock");int H=c*2/3/w;byte* y=(byte*)p,uv=y+w*H;using(Bitmap o=new Bitmap(w,h,PixelFormat.Format32bppRgb)){BitmapData d=o.LockBits(new Rectangle(0,0,w,h),ImageLockMode.WriteOnly,PixelFormat.Format32bppRgb);for(int j=0;j<h;j++){byte* u=(byte*)d.Scan0+j*d.Stride;for(int i=0;i<w;i++){double Y=1.16438*(y[j*w+i]-16),U=uv[(j/2)*w+(i&~1)]-128,V=uv[(j/2)*w+(i|1)]-128;u[i*4+2]=K(Y+1.79274*V);u[i*4+1]=K(Y-.21325*U-.53291*V);u[i*4]=K(Y+2.11240*U);u[i*4+3]=255;}}o.UnlockBits(d);o.Save(cik,ImageFormat.Png);}F<N0>(b,4)(b);Marshal.Release(b);}Marshal.Release(s);n++;}
  Console.WriteLine(v+" "+w+"x"+h+" fps "+((double)(f>>32)/(f&0xffffffff)).ToString("0.##")+" okunan kare "+n+" son zaman "+(son/1e7).ToString("0.###")+" sn");}
}
