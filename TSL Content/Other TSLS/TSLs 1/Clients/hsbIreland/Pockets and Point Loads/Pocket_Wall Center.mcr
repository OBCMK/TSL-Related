#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"inch");


double dWidthChoices[]={U(1.5),U(3),U(4.5),U(6),U(7.5),U(9),U(10.5),U(12)};
int cutWidthChoices[]={1,2,3,4,5,6,7,8};
PropDouble ctWidth(0,dWidthChoices,"Depth A");
int cutWidth = cutWidthChoices[dWidthChoices.find(ctWidth,0)];

PropDouble cutHeigth(1,U(9.25),"Depth B");

String sType[]= {"Top of Wall","Bottom of Wall"};
int nColorofPLine[]={3,1};
int nTypeChoice[]={1,-1};

PropString pTopBot (0,sType,"Pocket Location");
int nType = nTypeChoice[sType.find(pTopBot,0)];
int nColor = nColorofPLine[sType.find(pTopBot,0)];

String sPCut [] ={"No","Yes"};
PropString pCut(1,sPCut,"Cut Top Plates");

//NC Prop
String arSMill[] = {T("Do not mill"),T("Apply milling")};
PropString strMill(2,arSMill,T("Milling"),0);

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strSide(3,arSSide,T("Side"),0);
int nSide = arNSide[arSSide.find(strSide,0)];

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(4,arSTurn,T("Turning direction"),0);
int nTurn = arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(5,arSOShoot,T("Overshoot"),0);
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(6,arSVacuum,T("Vacuum"),0);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,0)];

//	Select Element And A Point
if (_bOnInsert){
	showDialog();
	_Element.append(getElement());
	_Pt0 = getPoint("Select Point");
}

//	If There Is A Element Selected, Continue. Otherwise Quit
if (_Element.length() == 0){
	eraseInstance();return;
}			
	//loop of all the ceated beams and Clear _Map
if(_Map.hasEntity("bm1")){
  Entity ent=_Map.getEntity("bm1");
  ent.dbErase();
}
if(_Map.hasEntity("bm2")){
  Entity ent=_Map.getEntity("bm2");
  ent.dbErase();
}
if(_Map.hasEntity("bm3")){
  Entity ent=_Map.getEntity("bm3");
  ent.dbErase();
}
if(_Map.hasEntity("bm4")){
  Entity ent=_Map.getEntity("bm4");
  ent.dbErase();
}
if(_Map.hasEntity("bm5")){
  Entity ent=_Map.getEntity("bm5");
  ent.dbErase();
}
if(_Map.hasEntity("bm6")){
  Entity ent=_Map.getEntity("bm6");
  ent.dbErase();
}
if(_Map.hasEntity("bm7")){
  Entity ent=_Map.getEntity("bm7");
  ent.dbErase();
}
if(_Map.hasEntity("bm8")){
  Entity ent=_Map.getEntity("bm8");
  ent.dbErase();
}
if(_Map.hasEntity("bm9")){
  Entity ent=_Map.getEntity("bm9");
  ent.dbErase();
}
if(_Map.hasEntity("bm10")){
  Entity ent=_Map.getEntity("bm10");
  ent.dbErase();
}
_Map = Map();

//	Set Element And Element Co-Ordinate System
Element el = _Element[0];
Beam arBm[] = el.beam();
Beam arbmToSub[0];
CoordSys csEl = el.coordSys();

//Use these values to set the module name
String sElNr = el.number();
Point3d ptOO (0,0,0);
double dModule =abs(el.vecX().dotProduct(ptOO-_Pt0));
//	Create Array Of All Beams In The Element, Get Center Point Of Element

Point3d ptElc;
ptElc.setToAverage(el.plOutlineWall().vertexPoints(true));
//	Set Vector Directions Of The Element
Vector3d vecXX = csEl.vecX();
Vector3d vecYY = csEl.vecY();

//Creat an array of beams to split
Beam arbmToSplit[0];
Beam arAnglePlate[0];
for (int i=0; i<arBm.length();i++){
	if(arBm[i].type()==_kSFTopPlate||arBm[i].type()==_kTopPlate||arBm[i].type()==_kSFBottomPlate){	
		arbmToSplit.append(arBm[i]);
	}
	if(arBm[i].type()==(_kSFAngledTPRight)||arBm[i].type()==(_kSFAngledTPLeft)){
		arAnglePlate.append(arBm[i]);
	}
}
//Check if wall is at an angle
if(arAnglePlate.length()>0){
	reportMessage("This TSL does not support the current situation. Please check with Randy at rl@hsb-cad.com to see what can be done");
	eraseInstance();
}
//	Create An Array Of All Vertical Beams, Sort Them, If None, Quit
Beam arVStuds[] = vecXX.filterBeamsPerpendicularSort(arBm);
if (arVStuds.length() == 0) return;

Beam arVToChk[0];
for (int i=0; i<arVStuds.length()-1;i++){
	arVToChk.append(arVStuds[i]);
}
//	Get Last Beam In Array of Studs
Beam bmLast = arVStuds[arVStuds.length()-1];
Point3d ptLastSud=bmLast.ptCen();
double dWidthLast = abs(bmLast.dD(vecYY));
//	Find extreme points of el using a PLine and Find pt on top and bot
PLine pl = el.plEnvelope();
double dDistUp = abs(el.vecY().dotProduct(pl.ptStart()-pl.ptMid()));
double dToPtOrg = abs(el.vecX().dotProduct(_Pt0-el.ptOrg()));
//	Check if extreme points are correct
Point3d ptVeryBot = el.ptOrg()+el.vecX()*dToPtOrg-el.vecZ()*0.5*dWidthLast;
Point3d ptVeryTop = ptVeryBot+el.vecY()*dDistUp;

//	Place a BeamCut Tool
Point3d ptcut;
if (nType==1){
	ptcut = ptVeryTop-vecYY*cutHeigth;
}
else{
	ptcut = ptVeryBot+vecYY*cutHeigth;
}
Body bd11(ptcut,vecXX,vecYY, el.vecZ(),ctWidth+U(0.125),2*cutHeigth, U(18), 0,nType,0);bd11.vis(7);
SolidSubtract bd1 (bd11,_kSubtract);
//Remove inteffering beams
for (int i=0; i<arVToChk.length();i++){
	double dtest=abs(vecXX.dotProduct(arVToChk[i].ptCen()-ptVeryTop));
	if (dtest<(ctWidth+U(1.5))){
		arVToChk[i].dbErase();
	}
}

//Creating beams
Beam bm1;
Beam bm2;
Beam bm3;
Beam bm4;
Beam bm5;
Beam bm6;
Beam bm7;
Beam bm8;
Beam bm9;
Beam bm10;
Point3d ptBot = ptVeryBot+el.vecX()*0.5*ctWidth+el.vecY()*U(1.5);ptBot.vis(1);ptVeryBot.vis(5);
Point3d ptBot1 = ptBot;
Point3d ptBot2 = ptBot1-vecXX*bmLast.dW();
Point3d ptBot3 = ptBot2-vecXX*bmLast.dW();
Point3d ptBot4 = ptBot3-vecXX*bmLast.dW();
Point3d ptBot5 = ptBot4-vecXX*bmLast.dW();
Point3d ptBot6 = ptBot5-vecXX*bmLast.dW();
Point3d ptBot7 = ptBot6-vecXX*bmLast.dW();
Point3d ptBot8 = ptBot7-vecXX*bmLast.dW();
Point3d ptBot9 = ptBot8-vecXX*bmLast.dW();
Point3d ptBot10 = ptBot9-vecXX*bmLast.dW();
double dTotalSL = bmLast.dL();
double dSL = bmLast.solidLength();
double dSH = bmLast.dH();

//	Start creating the beams

bm1.dbCreate(ptBot1,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
bm1.setColor(2);	bm1.setHsbId("138");	bm1.setType(_kStud);
bm1.assignToElementGroup(el,true,0,'Z');		bm1.setModule(sElNr+dModule); _Map.setEntity("bm1",bm1);

if(cutWidth==1||cutWidth==2||cutWidth==3||cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){
	bm2.dbCreate(ptBot2,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm2.setColor(2);	bm2.setHsbId("138");	bm2.setType(_kStud);
	bm2.assignToElementGroup(el,true,0,'Z');		bm2.setModule(sElNr+dModule); _Map.setEntity("bm2",bm2);
}
if(cutWidth==1||cutWidth==2||cutWidth==3||cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){
	bm3.dbCreate(ptBot3,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm3.setColor(2);	bm3.setHsbId("138");	bm3.setType(_kStud);
	bm3.assignToElementGroup(el,true,0,'Z');bm3.setModule(sElNr+dModule);
	arbmToSub.append(bm2); _Map.setEntity("bm3",bm3);
}
if(cutWidth==2||cutWidth==3||cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){
	bm4.dbCreate(ptBot4,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm4.setColor(2);	bm4.setHsbId("138");	bm4.setType(_kStud);
	bm4.assignToElementGroup(el,true,0,'Z');bm4.setModule(sElNr+dModule);
	arbmToSub.append(bm3); _Map.setEntity("bm4",bm4);
}
if(cutWidth==3||cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){	
	bm5.dbCreate(ptBot5,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm5.setColor(2);	bm5.setHsbId("138");	bm5.setType(_kStud);
	bm5.assignToElementGroup(el,true,0,'Z');bm5.setModule(sElNr+dModule);
	arbmToSub.append(bm4); _Map.setEntity("bm5",bm5);
}
if(cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){	
	bm6.dbCreate(ptBot6,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm6.setColor(2);	bm6.setHsbId("138");	bm6.setType(_kStud);
	bm6.assignToElementGroup(el,true,0,'Z');bm6.setModule(sElNr+dModule);
	arbmToSub.append(bm5); _Map.setEntity("bm6",bm6);
}
if(cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){	
	bm7.dbCreate(ptBot7,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm7.setColor(2);	bm7.setHsbId("138");	bm7.setType(_kStud);
	bm7.assignToElementGroup(el,true,0,'Z');bm7.setModule(sElNr+dModule);
	arbmToSub.append(bm6); _Map.setEntity("bm7",bm7);
}
if(cutWidth==6||cutWidth==7||cutWidth==8){	
	bm8.dbCreate(ptBot8,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm8.setColor(2);	bm8.setHsbId("138");	bm8.setType(_kStud);
	bm8.assignToElementGroup(el,true,0,'Z');bm8.setModule(sElNr+dModule);
	arbmToSub.append(bm7); _Map.setEntity("bm8",bm8);
}
if(cutWidth==7||cutWidth==8){	
	bm9.dbCreate(ptBot9,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm9.setColor(2);	bm9.setHsbId("138");	bm9.setType(_kStud);
	bm9.assignToElementGroup(el,true,0,'Z');bm9.setModule(sElNr+dModule);
	arbmToSub.append(bm8); _Map.setEntity("bm9",bm9);
}
if(cutWidth==8){	
	bm10.dbCreate(ptBot10,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,-1,0);
	bm10.setColor(2);	bm10.setHsbId("138");	bm10.setType(_kStud);
	bm10.assignToElementGroup(el,true,0,'Z');bm10.setModule(sElNr+dModule);
	arbmToSub.append(bm9); _Map.setEntity("bm10",bm10);
}
//Define points for the marking
_Pt0 = ptVeryBot;
Point3d ptMark1 = ptcut-ctWidth*0.5*el.vecX()-dSH*0.5*el.vecZ();ptMark1.vis(3);//ptVeryTop-vecXX*ctWidth-vecYY*cutHeigth;ptcut.vis(1);
Point3d ptMark2 = ptMark1+dSH*el.vecZ();ptMark2.vis(3);
Point3d ptMark3 = ptMark1+ctWidth*vecXX;ptMark3.vis(3);
Point3d ptMark4 = ptMark2+ctWidth*vecXX;ptMark4.vis(3);
Point3d ptSplit = ptMark2+ctWidth*0.5*vecXX;ptSplit.vis(3);
double dSplitBmL = abs(el.vecX().dotProduct(ptMark1-ptMark3));
////////////////////////////////////////////////////////////////////////////////////////////////
if(pCut=="Yes"){
//Join Slpit Plate if needed
Beam bmSplit1[0];
Beam bmSplit2[0];
Beam bmSplit3[0];
Beam bmSplit4[0];
Beam bmSplit5[0];
Beam bmSplit6[0];

for (int i=0; i<arBm.length();i++){
	String sInfo = arBm[i].information();
	if (sInfo == "Split 1"){bmSplit1.append(arBm[i]);}
	if (sInfo == "Split 2"){bmSplit2.append(arBm[i]);}
	if (sInfo == "Split 3"){bmSplit3.append(arBm[i]);}
	if (sInfo == "Split 4"){bmSplit3.append(arBm[i]);}
	if (sInfo == "Split 5"){bmSplit3.append(arBm[i]);}
	if (sInfo == "Split 6"){bmSplit3.append(arBm[i]);}
}
//Return Info to nothing
if ( bmSplit1.length()>1){bmSplit1[0].dbJoin(bmSplit1[1]);bmSplit1[0].setInformation("");}
if ( bmSplit2.length()>1){bmSplit2[0].dbJoin(bmSplit2[1]);bmSplit2[0].setInformation("");}
if ( bmSplit3.length()>1){bmSplit3[0].dbJoin(bmSplit3[1]);bmSplit3[0].setInformation("");}
if ( bmSplit4.length()>1){bmSplit4[0].dbJoin(bmSplit4[1]);bmSplit4[0].setInformation("");}
if ( bmSplit5.length()>1){bmSplit5[0].dbJoin(bmSplit5[1]);bmSplit5[0].setInformation("");}
if ( bmSplit6.length()>1){bmSplit6[0].dbJoin(bmSplit6[1]);bmSplit6[0].setInformation("");}

//Define cuts
Cut cut1(ptMark1,el.vecX());
cut1.setMustCut(TRUE);
Cut cut2(ptMark3,-el.vecX());
cut2.setMustCut(TRUE);

//Define how to Split and what to Subtract
Beam bmToSplit[0];
for (int i=0; i<arbmToSplit.length();i++){
	Body bmBd = arbmToSplit[i].realBody();
	if (bmBd.hasIntersection(bd11)){	
		bmToSplit.append(arbmToSplit[i]);
	}
}
int nSL;
nSL = bmToSplit.length();
Beam bmFirst;
Beam bmSecond;
Beam bmThird;
Beam bmNew1;
Beam bmNew2;
Beam bmNew3;

if(nSL==1){//1
	bmFirst = bmToSplit[0];
	bmFirst.setInformation("Split 1");
	bmNew1= bmFirst.dbCopy();

	bmFirst.addTool(cut1,true);
	bmNew1.addTool(cut2,true);
}
if(nSL==2){
	bmFirst = bmToSplit[0];
	bmFirst.setInformation("Split 2");
	bmNew1= bmFirst.dbCopy();
	bmSecond = bmToSplit[1];
	bmSecond.setInformation("Split 3");
	bmNew2= bmSecond.dbCopy();

	bmFirst.addTool(cut1,true);
	bmNew1.addTool(cut2,true);
	bmSecond.addTool(cut1,true);
	bmNew2.addTool(cut2,true);
}
if(nSL==3){
	bmFirst = bmToSplit[0];
	bmFirst.setInformation("Split 4");
	bmNew1= bmFirst.dbCopy();
	bmSecond = bmToSplit[1];
	bmSecond.setInformation("Split 5");
	bmNew2= bmSecond.dbCopy();
	bmThird = bmToSplit[2];
	bmThird.setInformation("Split 6");
	bmNew3= bmThird.dbCopy();

	bmFirst.addTool(cut1,true);
	bmNew1.addTool(cut2,true);
	bmSecond.addTool(cut1,true);
	bmNew2.addTool(cut2,true);
	bmThird.addTool(cut1,true);
	bmNew3.addTool(cut2,true);
}
if(nSL>3){
	reportMessage("This TSL does not support the current situation. Please check with Randy at rl@hsb-cad.com to see what can be done");
	eraseInstance();
}
}
//Add the Sub tool to certain beams
for (int i=0; i<arbmToSub.length();i++){
	arbmToSub[i].addTool(bd1);
}

//Mark an X for the Pocket
Display dp(nColor);
PLine plX1(ptMark2,ptMark3);
PLine plX2(ptMark1,ptMark4);
dp.draw(plX1);
dp.draw(plX2);

//Applying NC
PLine plFront(el.vecZ());
PLine plBack(el.vecZ());

plFront.addVertex(ptMark4+(el.vecY()*cutHeigth*nType));
plFront.addVertex(ptMark4);
plFront.addVertex(ptMark2);
plFront.addVertex(ptMark2+(el.vecY()*cutHeigth*nType));

plBack.addVertex(ptMark3+(el.vecY()*cutHeigth*nType));
plBack.addVertex(ptMark3);
plBack.addVertex(ptMark1);
plBack.addVertex(ptMark1+(el.vecY()*cutHeigth*nType));

ElemMill elMill1(1,plFront,0,nToolingIndex,nSide,nTurn,nOShoot);
elMill1.setVacuum(nVacuum);


ElemMill elMill2(-1,plBack,0,nToolingIndex,nSide,nTurn,nOShoot);
elMill2.setVacuum(nVacuum);


if (strMill == "Apply milling"){
	el.addTool(elMill1);
	el.addTool(elMill2);
}








#End
#BeginThumbnail
begin 644 pcktce~1.jpg
M_]C_X``02D9)1@`!`@$`%@`6``#_X12817AI9@``34T`*@````@`!P$2``,`
M```!``$```$:``4````!````8@$;``4````!````:@$H``,````!``(```$Q
M``(````4````<@$R``(````4````AH=I``0````!````G````,@````6````
M`0```!8````!061O8F4@4&AO=&]S:&]P(#<N,``R,#`U.C`Y.C`W(#$V.C`W
M.C`R``````.@`0`#`````?__``"@`@`$`````0```3B@`P`$`````0```/P`
M````````!@$#``,````!``8```$:``4````!```!%@$;``4````!```!'@$H
M``,````!``(```(!``0````!```!)@("``0````!```3:@````````!(````
M`0```$@````!_]C_X``02D9)1@`!`@$`2`!(``#_[0`,061O8F5?0TT``O_N
M``Y!9&]B90!D@`````'_VP"$``P("`@)"`P)"0P1"PH+$14/#`P/%1@3$Q43
M$Q@1#`P,#`P,$0P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P!#0L+#0X-
M$`X.$!0.#@X4%`X.#@X4$0P,#`P,$1$,#`P,#`P1#`P,#`P,#`P,#`P,#`P,
M#`P,#`P,#`P,#`P,#/_``!$(`&<`@`,!(@`"$0$#$0'_W0`$``C_Q`$_```!
M!0$!`0$!`0`````````#``$"!`4&!P@)"@L!``$%`0$!`0$!``````````$`
M`@,$!08'"`D*"Q```00!`P($`@4'!@@%`PPS`0`"$0,$(1(Q!4%181,B<8$R
M!A21H;%"(R054L%B,S1R@M%#!R624_#A\6-S-1:BLH,F1)-49$7"HW0V%])5
MXF7RLX3#TW7C\T8GE*2%M)7$U.3TI;7%U>7U5F9VAI:FML;6YO8W1U=G=X>7
MI[?'U^?W$0`"`@$"!`0#!`4&!P<&!34!``(1`R$Q$@1!46%Q(A,%,H&1%*&Q
M0B/!4M'P,R1BX7*"DD-3%6-S-/$E!A:BLH,')C7"TD235*,79$55-G1EXO*S
MA,/3=>/S1I2DA;25Q-3D]*6UQ=7E]59F=H:6IK;&UN;V)S='5V=WAY>GM\?_
MV@`,`P$``A$#$0`_`-')RL?$J];)M;35.W>\P"?W&_G/=_45.OZP]#L=L;FU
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
M```````$````>#A"24T$&0``````!````!XX0DE-`_,```````D`````````
M``$`.$))300*```````!```X0DE-)Q````````H``0`````````!.$))30/U
M``````!(`"]F9@`!`&QF9@`&```````!`"]F9@`!`*&9F@`&```````!`#(`
M```!`%H````&```````!`#4````!`"T````&```````!.$))30/X``````!P
M``#_____________________________`^@`````____________________
M_________P/H`````/____________________________\#Z`````#_____
M________________________`^@``#A"24T$"```````$`````$```)````"
M0``````X0DE-!!X```````0`````.$))300:``````,]````!@``````````
M````_````3@````$`%``8P!K`'0````!``````````````````````````$`
M`````````````3@```#\``````````````````````$`````````````````
M````````$`````$```````!N=6QL`````@````9B;W5N9'-/8FIC`````0``
M`````%)C=#$````$`````%1O<"!L;VYG``````````!,969T;&]N9P``````
M````0G1O;6QO;F<```#\`````%)G:'1L;VYG```!.`````9S;&EC97-6;$QS
M`````4]B:F,````!```````%<VQI8V4````2````!W-L:6-E241L;VYG````
M``````=G<F]U<$E$;&]N9P`````````&;W)I9VEN96YU;0````Q%4VQI8V5/
M<FEG:6X````-875T;T=E;F5R871E9`````!4>7!E96YU;0````I%4VQI8V54
M>7!E`````$EM9R`````&8F]U;F1S3V)J8P````$```````!28W0Q````!```
M``!4;W`@;&]N9P``````````3&5F=&QO;F<``````````$)T;VUL;VYG````
M_`````!29VAT;&]N9P```3@````#=7)L5$585`````$```````!N=6QL5$58
M5`````$```````!-<V=E5$585`````$```````9A;'1486=415A4`````0``
M````#F-E;&Q497AT27-(5$U,8F]O;`$````(8V5L;%1E>'1415A4`````0``
M````"6AO<GI!;&EG;F5N=6T````/15-L:6-E2&]R>D%L:6=N````!V1E9F%U
M;'0````)=F5R=$%L:6=N96YU;0````]%4VQI8V5697)T06QI9VX````'9&5F
M875L=`````MB9T-O;&]R5'EP965N=6T````115-L:6-E0D=#;VQO<E1Y<&4`
M````3F]N90````ET;W!/=71S971L;VYG``````````IL969T3W5T<V5T;&]N
M9P`````````,8F]T=&]M3W5T<V5T;&]N9P`````````+<FEG:'1/=71S971L
M;VYG```````X0DE-!!$```````$!`#A"24T$%```````!````!,X0DE-!`P`
M````$X8````!````@````&<```&```":@```$VH`&``!_]C_X``02D9)1@`!
M`@$`2`!(``#_[0`,061O8F5?0TT``O_N``Y!9&]B90!D@`````'_VP"$``P(
M"`@)"`P)"0P1"PH+$14/#`P/%1@3$Q43$Q@1#`P,#`P,$0P,#`P,#`P,#`P,
M#`P,#`P,#`P,#`P,#`P,#`P!#0L+#0X-$`X.$!0.#@X4%`X.#@X4$0P,#`P,
M$1$,#`P,#`P1#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#/_``!$(`&<`
M@`,!(@`"$0$#$0'_W0`$``C_Q`$_```!!0$!`0$!`0`````````#``$"!`4&
M!P@)"@L!``$%`0$!`0$!``````````$``@,$!08'"`D*"Q```00!`P($`@4'
M!@@%`PPS`0`"$0,$(1(Q!4%181,B<8$R!A21H;%"(R054L%B,S1R@M%#!R62
M4_#A\6-S-1:BLH,F1)-49$7"HW0V%])5XF7RLX3#TW7C\T8GE*2%M)7$U.3T
MI;7%U>7U5F9VAI:FML;6YO8W1U=G=X>7I[?'U^?W$0`"`@$"!`0#!`4&!P<&
M!34!``(1`R$Q$@1!46%Q(A,%,H&1%*&Q0B/!4M'P,R1BX7*"DD-3%6-S-/$E
M!A:BLH,')C7"TD235*,79$55-G1EXO*SA,/3=>/S1I2DA;25Q-3D]*6UQ=7E
M]59F=H:6IK;&UN;V)S='5V=WAY>GM\?_V@`,`P$``A$#$0`_`-')RL?$J];)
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
M;P!P`"``-P`N`#`````!`#A"24T$!@``````!__\`````0$`_^$22&AT='`Z
M+R]N<RYA9&]B92YC;VTO>&%P+S$N,"\`/#]X<&%C:V5T(&)E9VEN/2?ON[\G
M(&ED/2=7-4TP37!#96AI2'IR95-Z3E1C>FMC.60G/SX*/#]A9&]B92UX87`M
M9FEL=&5R<R!E<V,](D-2(C\^"CQX.GAA<&UE=&$@>&UL;G,Z>#TG861O8F4Z
M;G,Z;65T82\G('@Z>&%P=&L])UA-4"!T;V]L:VET(#(N."XR+3,S+"!F<F%M
M97=O<FL@,2XU)SX*/')D9CI21$8@>&UL;G,Z<F1F/2=H='1P.B\O=W=W+G<S
M+F]R9R\Q.3DY+S`R+S(R+7)D9BUS>6YT87@M;G,C)R!X;6QN<SII6#TG:'1T
M<#HO+VYS+F%D;V)E+F-O;2]I6"\Q+C`O)SX*"B`\<F1F.D1E<V-R:7!T:6]N
M(&%B;W5T/2=U=6ED.F8S,V0U,V(Q+3%F9&$M,3%D82TY-&(X+6(W,#0R,&0X
M.6(R-2<*("!X;6QN<SIX87!-33TG:'1T<#HO+VYS+F%D;V)E+F-O;2]X87`O
M,2XP+VUM+R<^"B`@/'AA<$U-.D1O8W5M96YT240^861O8F4Z9&]C:60Z<&AO
M=&]S:&]P.CEC934Y,S`Q+3%F9#DM,3%D82TY-&(X+6(W,#0R,&0X.6(R-3PO
M>&%P34TZ1&]C=6UE;G1)1#X*(#PO<F1F.D1E<V-R:7!T:6]N/@H*/"]R9&8Z
M4D1&/@H\+W@Z>&%P;65T83X*("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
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
'A4`JA4#_V0``
`
end
23002






#End
