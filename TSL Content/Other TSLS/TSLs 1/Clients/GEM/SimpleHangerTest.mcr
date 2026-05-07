#Version 8
#BeginDescription

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 47
#KeyWords 
#BeginContents
_X0.visualize(_Pt0,1);
_Y0.visualize(_Pt0,3);
_Z0.visualize(_Pt0,150);
U(1,"mm");

PropDouble RS(0,U(-2,"mm"),T("Offset length"));
int dList[]={0};
String YesNo[]={T("Yes"),T("No")};
String MarkList[]={T("Marking"),T("Marking + Text"),T("Marking + Number"),T("None")};
String IAList[]={T("Outside"),T("Inside")};
PropString Ausblattung(1,YesNo,T("Bottom milling"),1);
PropString Markierung(2,MarkList,T("Marking"));
int nMarkType = MarkList.find(Markierung);
PropString IA(3,IAList,T("Orientation"));

String sArLayer[] = {"'T' " + T("Tool"),"'I' " + T("Information"), "'J' " + T("Autoinfo")};
PropString sLayer(4,sArLayer,T("Layer"));
int nLayer = sArLayer.find(sLayer);

PropInt nColor (1,252,T("Color"));
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(252);
		
double HB,GF,T1,T2,B1,B2,BlechH,EFO,dH1,dH2,dH3,d5H1,d5H2,d5B1,d5B2,SchH;
int BMFNr,KDrill,SDrill5a,SDrill5b,SDrill9,SDrill11,AnzGF,AnzNagel,I_A;
double BlechD=U(2);
double KBlechT;
//Maß der Einfräsung festlegen

if (Ausblattung==T("No"))
	EFO=0;//EFO=Offset der Einfräsung
else if (Ausblattung==T("Yes"))
	EFO=BlechD;
dList.setLength(0);
if (IA==T("Outside")) {
I_A=1;
if (_Beam0.dD(_Y0)>=U(140)){
	HB=U(140);
	dList.append(3521);
}
else if  (_Beam0.dD(_Y0)>=U(127)){
	HB=U(127);
	dList.append(3518);
}
else if  (_Beam0.dD(_Y0)>=U(120)){
	HB=U(120);
	dList.append(3421);	dList.append(3515);
}

else if  (_Beam0.dD(_Y0)>=U(115)){
	HB=U(115);
	dList.append(3418);	dList.append(3512);
}

else if  (_Beam0.dD(_Y0)>=U(100)){
	HB=U(100);
	dList.append(3318);	dList.append(3415);	dList.append(3509);
}

else if  (_Beam0.dD(_Y0)>=U(98)){
	HB=U(98);
	dList.append(3317);
}
else if  (_Beam0.dD(_Y0)>=U(90)){
	HB=U(90);
	dList.append(3315);
}
else if  (_Beam0.dD(_Y0)>=U(80)){
	HB=U(80);
	dList.append(3221);	dList.append(3312);
	dList.append(3412);	dList.append(3506);
}
else if  (_Beam0.dD(_Y0)>=U(76)){
	HB=U(76);
	dList.append(3218);	dList.append(3309);	dList.append(3409);
}
else if  (_Beam0.dD(_Y0)>=U(73)){
	HB=U(73);
	dList.append(3216);	dList.append(3308);	dList.append(3408);
}
else if  (_Beam0.dD(_Y0)>=U(70)){
	HB=U(70);
	dList.append(3215);	dList.append(3307);
}
else if  (_Beam0.dD(_Y0)>=U(64)){
	HB=U(64);
	dList.append(3115);	dList.append(3212);
}
else if  (_Beam0.dD(_Y0)>=U(60)){
	HB=U(60);
	dList.append(3112);	dList.append(3209);	dList.append(3306);
	dList.append(3406);	dList.append(3503);
}
else if  (_Beam0.dD(_Y0)>=U(51)){
	HB=U(51);
	dList.append(3009);	dList.append(3109);	dList.append(3206);
	dList.append(3303);	dList.append(3403);
}
else if  (_Beam0.dD(_Y0)>=U(48)){
	HB=U(48);
	dList.append(3007);	dList.append(3205);
	dList.append(3302);	dList.append(3501);
}
else if  (_Beam0.dD(_Y0)>=U(45)){
	HB=U(45);
	dList.append(3006);	dList.append(3106);
	dList.append(3204);	dList.append(3301);
}
else if  (_Beam0.dD(_Y0)>=U(40)){
	HB=U(40);
	dList.append(3003);	dList.append(3103);	dList.append(3203);
}
else if  (_Beam0.dD(_Y0)>=U(36)){
	HB=U(36);
	dList.append(3202);
}
}//end if Inside/Outside
else if (IA==T("Inside")) {
I_A=-1;

if (_Beam0.dD(_Y0)>=U(140)){
	HB=U(140);
	dList.append(4521);
}
else if  (_Beam0.dD(_Y0)>=U(120)){
	HB=U(120);
	dList.append(4421);	dList.append(4515);
}

else if  (_Beam0.dD(_Y0)>=U(115)){
	HB=U(115);
	dList.append(4418);	dList.append(4512);
}
else if  (_Beam0.dD(_Y0)>=U(100)){
	HB=U(100);
	dList.append(4318);	dList.append(4415);	dList.append(4509);
}

else if  (_Beam0.dD(_Y0)>=U(98)){
	HB=U(98);
	dList.append(4317);
}
else if  (_Beam0.dD(_Y0)>=U(90)){
	HB=U(90);
	dList.append(4315);
}
else if  (_Beam0.dD(_Y0)>=U(80)){
	HB=U(80);
	dList.append(4221);	dList.append(4312);
	dList.append(4412);	dList.append(4506);
}
else if  (_Beam0.dD(_Y0)>=U(76)){
	HB=U(76);
	dList.append(4218);
}
else if  (_Beam0.dD(_Y0)>=U(73)){
	HB=U(73);
	dList.append(4216);	dList.append(4308);
}
else if  (_Beam0.dD(_Y0)>=U(70)){
	HB=U(70);
	dList.append(4215);
}
else if  (_Beam0.dD(_Y0)>=U(64)){
	HB=U(64);
	dList.append(4115);	dList.append(4212);
}
else if  (_Beam0.dD(_Y0)>=U(60)){
	HB=U(60);
	dList.append(4112);	dList.append(4306);
}
else if  (_Beam0.dD(_Y0)>=U(51)){
	HB=U(51);
	dList.append(4009);	dList.append(4109);
}
else if  (_Beam0.dD(_Y0)>=U(48)){
	HB=U(48);
	dList.append(4003);	dList.append(4205);
	dList.append(4302);
}
else if  (_Beam0.dD(_Y0)>=U(45)){
	HB=U(45);
	dList.append(3006);	dList.append(3106);
	dList.append(3204);	dList.append(3301);
}
else if  (_Beam0.dD(_Y0)>=U(40)){
	HB=U(40);
	dList.append(4006);
}	
} //end if Inside/Outside


PropInt BMF_Nr(0,dList,T("BMF Nr."));

int found;
for (int i=0;i<dList.length();i++)
   if(dList[i]==BMF_Nr) found=i;
if (dList[found]>=4500) GF=500;
else if (dList[found]>=4400) GF=440;
else if (dList[found]>=4300) GF=380;
else if (dList[found]>=4200) GF=320;
else if (dList[found]>=4100) GF=260;
else if (dList[found]>=4000) GF=238;
else if (dList[found]>=3500) GF=500;
else if (dList[found]>=3400) GF=440;
else if (dList[found]>=3300) GF=380;
else if (dList[found]>=3200) GF=320;
else if (dList[found]>=3100) GF=260;
else if (dList[found]>=3000) GF=238;

Cut endcut (_Pt0- (RS+BlechD)*_X0, _X0);
_Beam0.addTool(endcut,1);

if(GF==238){
	T1=U(72);	           T2=U(38);
	B1=U(37); 	           B2=U(23);	
	dH1=U(26.5);
	d5H1=U(6);	d5H2=U(16);        
	KDrill=4;
	SDrill11=1;        SDrill5a=4;        SDrill5b=3;
	SchH=U(51);	
}
else if (GF==260){
	T1=U(72);   	T2=U(38);
	B1=U(37);   	B2=U(23);	
	dH1=U(17.5);	dH2=U(55);
	d5H1=U(17);	d5H2=U(7);
	d5B1=U(12);	d5B2=U(18);
	KDrill=4; 	
            SDrill11=2;         SDrill5a=4;        SDrill5b=4;
	SchH=U(62);
}
else if(GF==320){
	T1=U(80);  	T2=U(43);
	B1=U(40);  	B2=U(20);	
	dH1=U(27.5); 	dH2=U(67.5);
	KDrill=5; 
	d5H1=U(17);	d5H2=U(7);
	d5B1=U(12);	d5B2=U(18);
            SDrill11=2;         SDrill5a=5;         SDrill5b=5;
	SchH=U(82);
}
else if (GF==380){
	T1=U(80);  	T2=U(42);
	B1=U(40);  	B2=U(20);	
	dH1=U(27.5);	dH2=U(87.5);
	KDrill=6;
	d5H1=U(17);	d5H2=U(7);
	d5B1=U(13);	d5B2=U(20);
	SDrill11=2;         SDrill5a=6;         SDrill5b=6;
	SchH=U(102);
}
else if(GF==440){
	T1=U(87);  	T2=U(47);
	B1=U(42);  	B2=U(22);	
	dH1=U(17.5);	dH2=U(57.5);	dH3=U(97.5);
	d5H1=U(7);	d5H2=U(17);
	d5B1=U(15);	d5B2=U(20);
	KDrill=7;
	SDrill11=3;         SDrill5a=7;         SDrill5b=5;
	SchH=U(117);

}
else if(GF==500){
	T1=U(85);  	T2=U(48);
	B1=U(39);  	B2=U(19);
	dH1=U(30);	dH2=U(70);	dH3=U(130);
	d5H1=U(20);	d5H2=U(10);
	d5B1=U(12);	d5B2=U(20);
	KDrill=8;
	SDrill11=3;         SDrill5a=8;         SDrill5b=7;
	SchH=U(140);
	
}

BlechH=(U(GF)-HB)/2;
Point3d P3,P4,P5,P6,P7,P8;
//Körper linke Seite
P3=_Pt0-_Y0*HB/2-_Z0*0.5*_H0-_X0*BlechD+EFO*_Z0;
PLine Poly1(P3,P3-_X0*(T1-BlechD));
Poly1.addVertex(P3-_X0*(T2-BlechD)+_Z0*B1);
Poly1.addVertex(P3-_X0*(T2-BlechD)+_Z0*BlechH);
Poly1.addVertex(P3+_Z0*BlechH);
Body bd(Poly1,-_Y0*BlechD);
//MetalPart Koerper1(Poly1,-_Y0*BlechD);
P4=_Pt0+_Y0*HB/2-_Z0*0.5*_H0-_X0*BlechD+EFO*_Z0;
//Körper rechte Seite
PLine Poly2(P4,P4-_X0*(T1-BlechD));
Poly2.addVertex(P4-_X0*(T2-BlechD)+_Z0*B1);
Poly2.addVertex(P4-_X0*(T2-BlechD)+_Z0*BlechH);
Poly2.addVertex(P4+_Z0*BlechH);	
//MetalPart Koerper2(Poly2,_Y0*BlechD);
bd.addPart(Body(Poly2,_Y0*BlechD));

//Körper unten
//MetalPart BBlech (_Pt0-((0.5*_H0)-EFO)*_Z0-_X0*BlechD,-_X0,_Y0,-_Z0, T1-BlechD,(HB+2*BlechD),BlechD,1,0,1);
Body bdBBlech(_Pt0-((0.5*_H0)-EFO)*_Z0-_X0*BlechD,-_X0,_Y0,-_Z0, T1-BlechD,(HB+2*BlechD),BlechD,1,0,1);
bd.addPart(bdBBlech);

if (Ausblattung==T("Yes")){
   BeamCut EinFraes(_Pt0-((0.5*_H0)-EFO)*_Z0,_X0,_Y0, _Z0,T1,_W0,BlechD,-1,0,-1);
   _Beam0.addTool(EinFraes);
}
if (HB!=_Beam0.dD(_Y0)) {
BeamCut BCL(P3-_Z0*EFO+_X0*RS,_X0,_Y0,_Z0,T1,0.5*_W0,_H0,-1,-1,1);
_Beam0.addTool(BCL);
BeamCut BCR(P4-_Z0*EFO+_X0*RS,_X0,_Y0,_Z0,T1,0.5*_W0,_H0,-1,1,1);
_Beam0.addTool(BCR);
}
//Schenkel links
PLine Poly3(P3,P3+_Z0*BlechH);
Poly3.addVertex(P3+_Z0*BlechH-_Y0*B1*I_A);
Poly3.addVertex(P3+_Z0*(BlechH-SchH)-_Y0*B1*I_A);
//MetalPart Schenkel1(Poly3,_X0*BlechD);
bd.addPart(Body(Poly3,_X0*BlechD));

//Schenkel rechts
PLine Poly4(P4,P4+_Z0*BlechH);
Poly4.addVertex(P4+_Z0*BlechH+_Y0*B1*I_A);
Poly4.addVertex(P4+_Z0*(BlechH-SchH)+_Y0*B1*I_A);
//MetalPart Schenkel2(Poly4,_X0*BlechD);
bd.addPart(Body(Poly4,_X0*BlechD));

P5=_Pt0-_X0*BlechD-_Y0*B2*I_A-_Y0*0.5*HB+_Z0*BlechH-_Z0*_H0*0.5+_Z0*BlechD;//+_Z0*EFO;
P6=_Pt0-_X0*BlechD+_Y0*B2*I_A+_Y0*0.5*HB+_Z0*BlechH-_Z0*_H0*0.5+_Z0*BlechD;//+_Z0*EFO;

P7=P3+(BlechH-d5H1)*_Z0-d5B1*_Y0*I_A;
P8=P4+(BlechH-d5H1)*_Z0+d5B1*_Y0*I_A;
double SOffset;

SOffset=0;
P7=P3+(BlechH-d5H2)*_Z0-(d5B2+d5B1)*_Y0*I_A;
P8=P4+(BlechH-d5H2)*_Z0+(d5B2+d5B1)*_Y0*I_A;


String sHeightDesc, sWidthDesc;
sHeightDesc.formatUnit(BlechH, 2,0);
sWidthDesc.formatUnit(HB, 2,0);

String ModelBez ="BMF " + dList[found] ;
model("BMF " + dList[found]+ "    " + sWidthDesc + "x" + sHeightDesc);
String sWidth;
sWidth.formatUnit(HB,2,0);
dxaout("INFO",T("Width") +": " + sWidth + "mm, " + IA);//Bezeichnung
material(T("Stahl, verzinkt"));
AnzNagel=SDrill5a+SDrill5b+KDrill;
if (GF==440) AnzNagel=AnzNagel+1;
Hardware( T("Nagel"), T("Kammnägel"), T("BMF Kammnagel 4 x 40mm"), U("40.0000"), U("4.0000"), AnzNagel, T("verzinkt"), "");

//Markierung
Point3d pt1 = Line(P3,_X0).intersect(_Plf,0);
Point3d pt2 = Line(P4,_X0).intersect(_Plf,0);
Mark mrk; // default constructor
if (nMarkType == 0)//Markierung=="Riß")
    mrk = Mark(pt1,pt2,-_Z1);
else if (nMarkType == 1)//"Riß mit Bezeichnung"))
    mrk = Mark(pt1,pt2,-_Z1, ModelBez);
else if (nMarkType == 2)//"Riß mit Stabnummer"))
    mrk = Mark(pt1,pt2,-_Z1,0); // 0 is index of _Beam0
_Beam1.addTool(mrk);


setCompareKey(ModelBez + SDrill5a + SDrill5b + KDrill);

// assign to layer
	String sBmLayer = _Beam[0].layerName();
	int nFound = sBmLayer.find("hsb~",0);	
	int nCount = sBmLayer.find("+Z",0);

	if (nFound > -1){
		String sLeft = sBmLayer.left(nCount);
		String sRight = sBmLayer.right(sBmLayer.length()-nCount-2);		
		String sTslLayer;
		if (nLayer == 1){
			sTslLayer = sLeft + "+I" + sRight;}
		else if (nLayer == 2){
			sTslLayer = sLeft + "+J" + sRight;}
		else{
			sTslLayer = sLeft + "+T" + sRight;	}					
		assignToLayer(	sTslLayer );	
	}


// Display
	Display dp(nColor);
	
	
//export to dxa if linked to element
	Element el;
	el = _Beam1.element();
	if (el.bIsValid())
		exportWithElementDxa(el);
		
	Map mapSub;
	mapSub.setString("Name", T("BMF Balkenschuh"));
	mapSub.setInt("Qty", 1);
	mapSub.setDouble("Width", HB);
	mapSub.setDouble("Length", 0);
	mapSub.setDouble("Height", 0);				
	mapSub.setString("Mat", T("|Steel, zincated|"));
	mapSub.setString("Grade", "");
	mapSub.setString("Info", "");
	mapSub.setString("Volume", "");						
	mapSub.setString("Profile", "");	
	mapSub.setString("Label", "");					
	mapSub.setString("Sublabel", "");	
	mapSub.setString("Type", "BMF" + dList[found] );						
	_Map.setMap("TSLBOM", mapSub);


// add no nailareas in element
	Element el0;
	el0 = _Beam0.element();
	if (el0.bIsValid())
	{
		Vector3d vz0 = el0.vecZ();
		int nSide;
		if (vz0.isCodirectionalTo(_Z0))	
			nSide = -1;
		else if (vz0.isCodirectionalTo(-_Z0))			
			nSide = 1;
		
		
		// add no nailareas in element if shoe is parallel to z-axis
		if (abs(nSide) == 1)
		{
			PLine plNN(nSide * _Z0);
			plNN.addVertex(_Pt0 - _Y0 * (0.5 * HB + BlechD + U(10)) - _X0 * (T1 + U(10)));
			plNN.addVertex(_Pt0 + _Y0 * (0.5 * HB + BlechD + U(10)) - _X0 * (T1 + U(10)));
			plNN.addVertex(_Pt0 + _Y0 * (0.5 * HB + BlechD + U(10)) + _X0 * U(10));		
			plNN.addVertex(_Pt0 - _Y0 * (0.5 * HB + BlechD + U(10)) + _X0 * U(10));		
			plNN.close();

			plNN.vis(3);
			//loop zones
			for (int i = 0; i < 5; i++)
			{
				int nZn = (i+1) * nSide;
				if (el0.zone(nZn).dH() > 0)
				{
					ElemNoNail elNN(nZn, plNN);
					el0.addTool(elNN);
				}
			}	
		}
		
		
		if (nLayer == 0)
			dp.elemZone(el, 0, 'T');
		else if (nLayer == 1)
			dp.elemZone(el, 0, 'I');			
		else if (nLayer == 2)
			dp.elemZone(el, 0, 'J');
		else
			dp.elemZone(el, 0, 'E');	
			
		assignToElementGroup(el0,TRUE,0, 'E');				
	}
		
		
// draw body
	dp.draw(bd);




















#End
#BeginThumbnail

#End
