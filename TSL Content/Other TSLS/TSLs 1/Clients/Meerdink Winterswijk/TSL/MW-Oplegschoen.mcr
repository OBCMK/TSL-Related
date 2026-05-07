#Version 8
#BeginDescription
v: 1.0  initial release		Date: 26/July/2007 	Author: Alberto Jena (aj@hsb-cad.com)


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1, "mm");
//Thickness
PropDouble dT(0, U(8), T("Dikte"));

//Main sizes
PropDouble dD1(1, U(200),"D1");
PropDouble dD2(2, U(150),"D2");
PropDouble dD3(3, U(75),"D3");
PropDouble dD4(4, U(25),"D4");

//Strips
PropString sStrip(0,"Aangelaste strip(s)", "-----------------------------");
sStrip.setReadOnly(TRUE);
//Strip 1
PropDouble dS1a(5, U(50), "S1a");
PropDouble dS1b(6, U(25), "S1b");
PropDouble dS1c(7, U(300), "S1c");
PropDouble dS1d(8, U(25), "S1d");
//Strip 2
PropDouble dS2a(9, U(50), "S2a");
PropDouble dS2b(10, U(25), "S2b");
PropDouble dS2c(11, U(300), "S2c");
PropDouble dS2d(12, U(25), "S2d");


//Drills Up
PropString sDrills(1,"Gaten", "-----------------------------");
sDrills.setReadOnly(TRUE);

PropDouble dDrillsOffset(13, U(0), T("Horizontale offset alle gaten"));
PropDouble dDrillUpSideOffset(14, U(50), T("Afstand tussen bovenste gaten"));
PropDouble dDrillUpVerticalOffset(15, U(25), T("Verticale offset bovenste gaten"));
PropDouble dDrillDownSideOffset(16, U(0), T("Horizontale offset onderste gat"));
PropDouble dDrillDownVerticalOffset(17, U(25), T("Verticale offset onderste gat"));
PropDouble dDrillSlotSideOffset(18, U(50), T("Horizontale offset gat(en) in strip(s)"));
PropDouble dDrillSlotVerticalOffset(19, U(0), T("Verticale offset gat(en) in strip(s)"));
PropDouble dDrillWidth(20, U(5), T("Breedte gaten"));
PropDouble dDrillLength(21, U(20), T("Lengte gaten"));

PropDouble dOffsetBeamX(22, U(0), T("Horizontale offset balk"));
PropDouble dOffsetBeamZ(23, U(0), T("Vertical offset balk"));

PropDouble dDiamDrillBeam(24, U(16), T("Diameter boring balk"));

//String strBeamLoc[]={T("Letf Side"), T("Right Side"), T("Center")};
//PropString prDrillLoc (1, strBeamLoc, T("Location Acording To The First Beam"));
//int nDrillLoc=strBeamLoc.find(prDrillLoc);


//Insert
if( _bOnInsert ){

	PrEntity ssE(T("Select one or two beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}
	if (_Beam.length()>2)
	{
		reportMessage (T("More than 2 beams are not allow"));
	}
	_Pt0 = getPoint(T("Selecteer een invoegpunt"));
	showDialogOnce();
	return;
}


//Vectors
//Vector3d vx = _XW;
//Vector3d vy = _YW;
//Vector3d vz = _ZW;
Vector3d vx = _Y0;
Vector3d vy = _X0;
Vector3d vz = _Z0;

Plane plX (_Pt0, vy);
Plane plY (_Pt0, vx);
Plane plZ (_Pt0, vz);

Point3d ptLocation;
if (_Beam.length()==2)
{
	Line ln (_Beam1.ptCen(), _Beam1.vecX());
	Point3d pt2 = ln.closestPointTo(_Pt0);
	ptLocation=LineSeg (_Pt0, pt2).ptMid();
	ptLocation=ptLocation+vx*(dOffsetBeamX)+vz*(dOffsetBeamZ);
	pt2.vis();
}else
{
	ptLocation=_Pt0+vx*(dOffsetBeamX)+vz*(dOffsetBeamZ);
}

_Map=Map();

View vxy(ptLocation, _XU, _YU, 0,0, U(200), U(200), 2);
View vyz(ptLocation, _YU, _ZU, U(400),U(400), U(200), U(200), 2);
View vxz(ptLocation, _XU, _ZU, U(800),U(800), U(200), U(200), 2);

//Point3d ptLocation=_Pt0+vx*(dOffsetBeamX)+vz*(dOffsetBeamZ);//=ptStrip1-vz*(_Beam0.dD(vz)*.5)+vx*(_Beam0.dD(vx)*.5);
ptLocation.vis(2);

//Main metalpart 
Point3d ptTop = ptLocation + vz * .5 * dD1 ;
Point3d ptBottomBack = ptLocation - vz * .5 * dD1 + vy * dT;

//Points for Strips
Point3d ptStrip1 = ptLocation - vx * dS1a - vz * dS1b;
Point3d ptStrip2 = ptLocation + vx * dS2a - vz * dS2b;

//Main metalparts
MetalPart mp1, mp2, mp3;

Body bd1, bd2, bd3;

if( dD1 > 0 && dD2 > 0 && dT > 0 ){
	bd1=Body (ptTop, vx, vy, vz, dD2, dT, dD1, 0, 1, -1);
	mp1= MetalPart (bd1);
}

if( dD3 > 0 && dD2 > 0 && dT > 0 ){
	bd2=Body (ptTop, vx, vy, vz, dD2, dD3, dT, 0, 1, -1);
	mp2 = MetalPart (bd2);
}

if( dD4 > 0 && dD2 > 0 && dT > 0 ){
	bd3=Body (ptBottomBack, vx, vy, vz, dD2, dD4, dT, 0, -1, 1);
	mp3 = MetalPart (bd3);
}

Body bdMain=bd1+bd2+bd3;

PlaneProfile ppMainV1=bdMain.shadowProfile(plX);
PLine plArrV1[]=ppMainV1.allRings();
PLine plV1=plArrV1[0];


PlaneProfile ppMainV2=bdMain.shadowProfile(plY);
PLine plArrV2[]=ppMainV2.allRings();
PLine plV2=plArrV2[0];

PlaneProfile ppMainV3=bdMain.shadowProfile(plZ);
PLine plArrV3[]=ppMainV3.allRings();
PLine plV3=plArrV3[0];


//Strip 1
MetalPart mpStrip1, mpStrip2;

Body bdStrip1, bdStrip2;
if( dT > 0 && dS1c > 0 && dS1d > 0 ){
	bdStrip1 = Body (ptStrip1, vx, vy, vz, dT, dS1c, dS1d, 0, -1, 0);
	mpStrip1 = MetalPart (bdStrip1);
}
//Strip 2
if( dT > 0 && dS2c > 0 && dS2d > 0 ){
	bdStrip2 = Body  (ptStrip2, vx, vy, vz, dT, dS2c, dS2d, 0, -1, 0);
	mpStrip2 = MetalPart (bdStrip2);
}
//Body bdStrip=bd1+bd2+bd3;

PlaneProfile ppStrip1V1=bdStrip1.shadowProfile(plX);
PLine plArrSt1V1[]=ppStrip1V1.allRings();
PLine plSt1V1=plArrSt1V1[0];

PlaneProfile ppStrip1V2=bdStrip1.shadowProfile(plY);
PLine plArrSt1V2[]=ppStrip1V2.allRings();
PLine plSt1V2=plArrSt1V2[0];

PlaneProfile ppStrip1V3=bdStrip1.shadowProfile(plZ);
PLine plArrSt1V3[]=ppStrip1V3.allRings();
PLine plSt1V3=plArrSt1V3[0];

PlaneProfile ppStrip2V1=bdStrip2.shadowProfile(plX);
PLine plArrSt2V1[]=ppStrip2V1.allRings();
PLine plSt2V1=plArrSt2V1[0];

PlaneProfile ppStrip2V2=bdStrip2.shadowProfile(plY);
PLine plArrSt2V2[]=ppStrip2V2.allRings();
PLine plSt2V2=plArrSt2V2[0];

PlaneProfile ppStrip2V3=bdStrip2.shadowProfile(plZ);
PLine plArrSt2V3[]=ppStrip2V3.allRings();
PLine plSt2V3=plArrSt2V3[0];

Point3d ptDril=ptLocation - vx*(dDrillsOffset);
Body bdDrill[0];

Body bdCut=bdMain;

BeamCut bc;
bc = BeamCut (ptDril + vz * dDrillUpVerticalOffset - vx * dDrillUpSideOffset, vx, vy, vz, dDrillLength, U(dT)*3, dDrillWidth, 0, 0, 0);
mp1.addTool (bc);
bdCut=bdMain;
bdCut.intersectWith(bc.cuttingBody());
bdCut.vis(1);
bdDrill.append(bdCut);

bc = BeamCut (ptDril + vz * dDrillUpVerticalOffset + vx * dDrillUpSideOffset, vx, vy, vz, dDrillLength, U(dT)*3, dDrillWidth, 0, 0, 0);
mp1.addTool (bc);
bdCut=bdMain;
bdCut.intersectWith(bc.cuttingBody());
bdCut.vis(1);
bdDrill.append(bdCut);

bc = BeamCut (ptDril - vz * dDrillDownVerticalOffset+ vx * dDrillDownSideOffset, vx, vy, vz, dDrillLength, U(dT)*3, dDrillWidth, 0, 0, 0);
mp1.addTool (bc);
bdCut=bdMain;
bdCut.intersectWith(bc.cuttingBody());
bdCut.vis(1);
bdDrill.append(bdCut);


Point3d ptMidStrips;
int bDrillStrip1 = FALSE;
int bDrillStrip2 = FALSE;
if( dT > 0 && dS1c > 0 && dS1d > 0 ){
	Point3d pt = ptStrip1- vy * (dS1c-dDrillSlotSideOffset) + vz * dDrillSlotVerticalOffset;
	bc = BeamCut (pt, vx, vy, vz, U(dT)*3, dDrillLength, dDrillWidth, 0, 0, 0);
	bdCut=bdStrip1;
	bdCut.intersectWith(bc.cuttingBody());
	bdCut.vis(1);
	bdDrill.append(bdCut);
	mpStrip1.addTool (bc);
	
	ptMidStrips = pt;
	bDrillStrip1 = TRUE;
}
if( dT > 0 && dS2c > 0 && dS2d > 0 ){
	Point3d pt = ptStrip2- vy * (dS2c-dDrillSlotSideOffset) + vz * dDrillSlotVerticalOffset;
	bc = BeamCut (pt, vx, vy, vz, U(dT)*3,dDrillLength, dDrillWidth, 0, 0, 0);
	bdCut=bdStrip2;
	bdCut.intersectWith(bc.cuttingBody());
	bdCut.vis(1);
	bdDrill.append(bdCut);
	mpStrip2.addTool (bc);
	
	if( bDrillStrip1 ){
		ptMidStrips = (ptMidStrips + pt)/2;
	}
	bDrillStrip2 = TRUE;
}
if( bDrillStrip1 || bDrillStrip2 ){
	Drill drillBm(ptMidStrips - vx * U(500), vx, U(1000), .5 * dDiamDrillBeam);
	int bNrOfDrills = drillBm.addMeToGenBeamsIntersect(_Beam);
}


// Have the PLines of all the Drills
Map mapView1;
Map mapView2;
Map mapView3;

int nIndex=0;
for (int i=0; i<bdDrill.length(); i++){
	PlaneProfile ppDrl1V1=bdDrill[i].shadowProfile(plX);
	PLine plArrDrl1V1[]=ppDrl1V1.allRings();
	PLine plDrl1V1=plArrDrl1V1[0];
	PlaneProfile ppDrl1V2=bdDrill[i].shadowProfile(plY);
	PLine plArrDrl1V2[]=ppDrl1V2.allRings();
	PLine plDrl1V2=plArrDrl1V2[0];
	PlaneProfile ppDrl1V3=bdDrill[i].shadowProfile(plZ);
	PLine plArrDrl1V3[]=ppDrl1V3.allRings();
	PLine plDrl1V3=plArrDrl1V3[0];
	
	Map mapPl1V1;
	mapPl1V1.setPLine("pl", plDrl1V1);
	mapPl1V1.setInt("nIndex", 2);

	Map mapPl1V2;
	mapPl1V2.setPLine("pl", plDrl1V2);
	mapPl1V2.setInt("nIndex", 2);

	Map mapPl1V3;
	mapPl1V3.setPLine("pl", plDrl1V3);
	mapPl1V3.setInt("nIndex", 2);
	
	mapView1.setMap("pl"+nIndex, mapPl1V1);
	mapView2.setMap("pl"+nIndex, mapPl1V2);
	mapView3.setMap("pl"+nIndex, mapPl1V3);

	nIndex++;
}

int nOffX=300;
int nOffY=400;

//Map of each individual PLine on each individual view
Map mapPl1V1;
mapPl1V1.setPLine("pl", plV1);
mapPl1V1.setInt("nIndex", 1);

Map mapPl1V2;
mapPl1V2.setPLine("pl", plV2);
mapPl1V2.setInt("nIndex", 1);

Map mapPl1V3;
mapPl1V3.setPLine("pl", plV3);
mapPl1V3.setInt("nIndex", 1);

Map mapPl2V1;
mapPl2V1.setPLine("pl", plSt1V1);
mapPl2V1.setInt("nIndex", 3);

Map mapPl2V2;
mapPl2V2.setPLine("pl", plSt1V2);
mapPl2V2.setInt("nIndex", 3);

Map mapPl2V3;
mapPl2V3.setPLine("pl", plSt1V3);
mapPl2V3.setInt("nIndex", 3);

Map mapPl3V1;
mapPl3V1.setPLine("pl", plSt2V1);
mapPl3V1.setInt("nIndex", 3);

Map mapPl3V2;
mapPl3V2.setPLine("pl", plSt2V2);
mapPl3V2.setInt("nIndex", 3);

Map mapPl3V3;
mapPl3V3.setPLine("pl", plSt2V3);
mapPl3V3.setInt("nIndex", 3);

//Map of each individual view with his own elements
mapView1.setMap("pl"+nIndex, mapPl1V1);
mapView2.setMap("pl"+nIndex, mapPl1V2);
mapView3.setMap("pl"+nIndex, mapPl1V3);

nIndex++;

mapView1.setMap("pl"+nIndex, mapPl2V1);
mapView2.setMap("pl"+nIndex, mapPl2V2);
mapView3.setMap("pl"+nIndex, mapPl2V3);

nIndex++;

mapView1.setMap("pl"+nIndex, mapPl3V1);
mapView2.setMap("pl"+nIndex, mapPl3V2);
mapView3.setMap("pl"+nIndex, mapPl3V3);

nIndex++;

mapView1.setInt("nOffsetX", 0);
mapView1.setInt("nOffsetY", 0);
mapView1.setVector3d("vx", vx);
mapView1.setVector3d("vy", vz);

mapView2.setInt("nOffsetX", 600);
mapView2.setInt("nOffsetY", 0);
mapView2.setVector3d("vx", vy);
mapView2.setVector3d("vy", vz);

mapView3.setInt("nOffsetX", 0);
mapView3.setInt("nOffsetY", 600);
mapView3.setVector3d("vx", vx);
mapView3.setVector3d("vy", vy);

//Map with a collection of all the views
Map mapShop;
mapShop.setMap("View0", mapView1);
mapShop.setMap("View1", mapView2);
mapShop.setMap("View2", mapView3);
mapShop.setPoint3d("pt", _Pt0);
mapShop.setVector3d("vx", vx);
mapShop.setVector3d("vy", vy);
mapShop.setVector3d("vz", vz);

//Adding to the global Map
_Map.setMap("ShopDrawing", mapShop);



#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&3`6@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHK+U+Q+H.C7"V^J:W
MIMC.R!UCNKI(F*Y(R`Q!QD$9]C0!J45Q-W\5_"L,4C6<]YJ4B2>6J65G(RR'
M=M)61@(R!R=V_&`<$U4_X6U8?]"]KGY6W_QZ@#T&BN$MOBOHLDA%YI^KV$>,
MB66W68$_W<0M(WJ<D8XZYP#?@^)?A*>98SJCVX.?WEW:36\2_P"])(BJOH,D
M9.!U(H`ZRBN?_P"$[\'_`/0UZ'_X,8?_`(JN@H`****`"BBB@`HJO8W]GJ=G
M'>6%W!=VLF=DT$@D1L$@X8<'!!'X58H`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***\'M?BOXZURP:^LK31+:QG
M+^6JB1KF-`Q'!8^67&."1M)QD`<4`>\5'//#:V\MQ<2QPP1(7DDD8*J*!DDD
M\``<YKYYN_$7BO4)(VO;SQ)((PP5(;JWM1SCD^0Z%NG&<XR?6LNX_L^XG:74
M]+NY[QL>9)=VDEU(W'&9</NXQCYC@8'&,!V`]VN_B/X.LTC)\16-PTC[%CLI
M/M4A."?N1;FQ@'G&/SK(E^+>CBXE2UTC6KN)"`)TMXXE?@'A971^,XR5'(.,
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
MU\7G_I5+79UD,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`***\6^*%_J]Q\2+/1;;7=4TZR32
M/M>W3[@PEI#,RDL1RW"C@],<8R<@'LL\\-K;RW%Q+'#!$A>221@JHH&223P`
M!SFOE;1?^262_P#7I<_S>M.X\.23S---=0W\SX+W&JVWVF=CT&9-RD@``#.2
M,=<8`:VE_P!B^!+S3_.\[RK2?]YMVYR&;ID^M,!U%%%:""BJ5]JUAINT7=RD
M;-T7DMWYP.<<'FK%NUW?Z>M]INCZQJ%N^?+>UTZ9U?!P<-MVG!![]C1=`2T5
MLZ;X#\>7UPT5QX?M-/0(6$MUJ2,I.1\H\M7.><],<'GIG5L_@WXIN87?4?$^
MGV,V=JQV5DTZ8X.[<[*=W48P1CW/"YD!R-%>KP_!S01,AO-1U>^@!R;>:6-%
M8CD'='&CC!P1AAR!VXK9L/AIX*TZ*2.+PUI\WF2&1GNXOM+ECC/SR[FQQTSC
MJ>YI<PSP&WU>TN]2_LVT,]S>[F46\%M)(Y*Y)P%4YP`3QZ5NVWAWQ+J"2G3_
M``WJ4KQCD7$7V09.<<S%,]/X<X[]1GZ'@@AM;>*WMXHX8(D"1QQJ%5%`P``.
M``.,5)2YF!RWPYTO4='\#6-EJUI]DOEDN))(/,639OGD<#<I(/##I74T45(!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!7&^+OAMI'C#5;?5+F]U2QO88#;^=I]P(R\>[<%;*
MD<$D\8Z\YP,=E10!YM=?"-1IYAT[Q7J\-P`HCENHX)U&",[AY:LW&>=PYYYZ
M'.;X/ZS-IUQ97/C""=9T9&D?2<,%88P-LP'Z5ZU10!Y3IGP6>+S?[6\6WUUG
M'E_9+2&WV]<YW!\]NF,8/7/&KI_P6\$69@EN=.FU*[B<.;F^N7D:0@Y&]00C
M`<#&W!`YSS7H-%%P,O3?#6@Z-<-<:7HFFV,[(4:2UM4B8KD'!*@'&0#CV%:E
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
K`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`?_V110
`

#End
