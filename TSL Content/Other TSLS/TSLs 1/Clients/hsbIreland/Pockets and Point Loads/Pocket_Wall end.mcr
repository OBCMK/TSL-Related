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

PropString pTopBot (0,sType,"Pocket Location");

int nTypeChoice[]={1,-1};
int nType = nTypeChoice[sType.find(pTopBot,0)];

int nColorofPLine[]={3,1};
int nColor = nColorofPLine[sType.find(pTopBot,0)];

String sCutPlates[]={"No","Yes"};
PropString pCut(1,sCutPlates,"Cut Plates");
PropString pCutLast(2,sCutPlates,"Cut Last Stud");

//NC Prop
String arSMill[] = {T("Do not mill"),T("Apply milling")};
PropString strMill(3,arSMill,T("Milling"),0);

PropInt nToolingIndex(0,0,T("Tooling index"));

String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strSide(4,arSSide,T("Side"),0);
int nSide = arNSide[arSSide.find(strSide,0)];

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(5,arSTurn,T("Turning direction"),0);
int nTurn = arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(6,arSOShoot,T("Overshoot"),0);
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(7,arSVacuum,T("Vacuum"),0);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,0)];

//	Select Element And A Point
if (_bOnInsert){
	showDialog();
	_Element.append(getElement());
	_Pt0 = getPoint("Select Point close to end of wall");
}

//	If There Is A Element Selected, Continue. Otherwise Quit
if (_Element.length() == 0){
	eraseInstance();return;
}			

//	Set Element And Element Co-Ordinate System
Element el = _Element[0];
Beam arBm[] = el.beam();
Beam arbmToSub[0];//= el.beam();

for (int i=0; i<arBm.length();i++){
	if(arBm[i].type()==_kSFTopPlate||arBm[i].type()==_kSFBottomPlate){
		if(pCut	=="Yes"){
			arbmToSub.append(arBm[i]);
		}
	}
}

CoordSys csEl = el.coordSys();
//Use these values to set the module name
String sElNr = el.number();
Point3d ptOO (0,0,0);
double dModule =abs(el.vecX().dotProduct(ptOO-_Pt0));
//	Create Array Of All Beams In The Element, Get Center Point Of Element

Point3d ptElc;
ptElc.setToAverage(el.plOutlineWall().vertexPoints(true));
//	Set Vector Directions Of The Element
Vector3d vecX = csEl.vecX();
Vector3d vecYY = csEl.vecY();
Vector3d vecXX;
int nFlag;
if (el.vecX().dotProduct(_Pt0-ptElc) < U(2)) {
	vecXX=-csEl.vecX();
	nFlag= -1;
}
	else{vecXX=csEl.vecX();
	nFlag= 1;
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
if(pCutLast=="Yes"){
	arbmToSub.append(bmLast);
}


double dDLast = abs(bmLast.dD(vecXX));
//	Find extreme points of el using a PLine
PLine pl = el.plEnvelope();
double dDistUp;
double dDistDn;
double dDistUp1 = bmLast.vecX().dotProduct(pl.ptMid()-bmLast.ptCen());
double dDistDn1 = bmLast.vecX().dotProduct(pl.ptStart()-bmLast.ptCen());
if(dDistUp1>0){
	dDistUp=dDistUp1;
	dDistDn=dDistDn1;
}
else{	dDistUp=dDistDn1;
	dDistDn=dDistUp1;
}
//Point3d ptVeryBot = bmLast.ptCen()+vecXX*0.5*bmLast.dW() -bmLast.vecX()*dDistDn;ptVeryBot.vis(2);
//Point3d ptVeryTop = bmLast.ptCen()+vecXX*0.5*bmLast.dW() -bmLast.vecX()*dDistUp;ptVeryTop.vis(2);
//	Check if extreme points are correct
Point3d ptVeryBot1 = bmLast.ptCen()+vecXX*0.5*bmLast.dW() -bmLast.vecX()*dDistDn;ptVeryBot1.vis(2);
Point3d ptVeryBot;
Point3d ptVeryTop;
double dcheck = abs(el.vecY().dotProduct(ptVeryBot1-el.ptOrg()));

//if(dcheck>U(1)){
ptVeryBot = bmLast.ptCen()+vecXX*0.5*bmLast.dW() +bmLast.vecX()*dDistDn;
ptVeryTop = bmLast.ptCen()+vecXX*0.5*bmLast.dW() +bmLast.vecX()*dDistUp;
//}
//else{
//ptVeryBot = bmLast.ptCen()+vecXX*0.5*bmLast.dW() +bmLast.vecX()*dDistUp;
//ptVeryTop = bmLast.ptCen()+vecXX*0.5*bmLast.dW() +bmLast.vecX()*dDistDn;
//}

//	Place a BeamCut Tool
Point3d ptcut;
if (nType==1){
	ptcut = ptVeryTop-vecXX*(ctWidth+U(0.0625))-vecYY*cutHeigth;
}
else{
	ptcut = ptVeryBot-vecXX*(ctWidth+U(0.0625))+vecYY*cutHeigth;ptVeryBot.vis(3);
}
BeamCut bd1(ptcut,vecXX,vecYY, el.vecZ(), 2*ctWidth,2*cutHeigth, U(18), 1,nType,0);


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
Point3d ptBot = bmLast.ptCen()-vecXX*0.5*bmLast.dW() -bmLast.vecX()*bmLast.dL()*0.5;
Point3d ptBot1 = ptBot;
Point3d ptBot2 = ptBot1-vecXX*bmLast.dW();
Point3d ptBot3 = ptBot2-vecXX*bmLast.dW();
Point3d ptBot4 = ptBot3-vecXX*bmLast.dW();
Point3d ptBot5 = ptBot4-vecXX*bmLast.dW();
Point3d ptBot6 = ptBot5-vecXX*bmLast.dW();
Point3d ptBot7 = ptBot6-vecXX*bmLast.dW();
Point3d ptBot8 = ptBot7-vecXX*bmLast.dW();
double dTotalSL = bmLast.dL();
double dSL = bmLast.solidLength();
double dSH = bmLast.dH();
//	Set Some properties to last beam
bmLast.setColor(2);
bmLast.setHsbId("138");
bmLast.setType(_kStud);
bmLast.setModule(sElNr+dModule);

//	Start creating the beams

bm1.dbCreate(ptBot1,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
bm1.setColor(2);	bm1.setHsbId("138");	bm1.setType(_kStud);
bm1.assignToElementGroup(el,true,0,'Z');		bm1.setModule(sElNr+dModule);

if(cutWidth==2||cutWidth==3||cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){
	bm2.dbCreate(ptBot2,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
	bm2.setColor(2);	bm2.setHsbId("138");	bm2.setType(_kStud);
	bm2.assignToElementGroup(el,true,0,'Z');		bm2.setModule(sElNr+dModule);
	arbmToSub.append(bm1);
}
if(cutWidth==3||cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){
	bm3.dbCreate(ptBot3,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
	bm3.setColor(2);	bm3.setHsbId("138");	bm3.setType(_kStud);
	bm3.assignToElementGroup(el,true,0,'Z');bm3.setModule(sElNr+dModule);
	arbmToSub.append(bm2);
}
if(cutWidth==4||cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){
	bm4.dbCreate(ptBot4,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
	bm4.setColor(2);	bm4.setHsbId("138");	bm4.setType(_kStud);
	bm4.assignToElementGroup(el,true,0,'Z');bm4.setModule(sElNr+dModule);
	arbmToSub.append(bm3);
}
if(cutWidth==5||cutWidth==6||cutWidth==7||cutWidth==8){	
	bm5.dbCreate(ptBot5,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
	bm5.setColor(2);	bm5.setHsbId("138");	bm5.setType(_kStud);
	bm5.assignToElementGroup(el,true,0,'Z');bm5.setModule(sElNr+dModule);
	arbmToSub.append(bm4);
}
if(cutWidth==6||cutWidth==7||cutWidth==8){	
	bm6.dbCreate(ptBot6,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
	bm6.setColor(2);	bm6.setHsbId("138");	bm6.setType(_kStud);
	bm6.assignToElementGroup(el,true,0,'Z');bm6.setModule(sElNr+dModule);
	arbmToSub.append(bm5);
}
if(cutWidth==7||cutWidth==8){	
	bm7.dbCreate(ptBot7,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
	bm7.setColor(2);	bm7.setHsbId("138");	bm7.setType(_kStud);
	bm7.assignToElementGroup(el,true,0,'Z');bm7.setModule(sElNr+dModule);
	arbmToSub.append(bm6);
}
if(cutWidth==8){	
	bm8.dbCreate(ptBot8,bmLast.vecX(),bmLast.vecY(),bmLast.vecZ(),dTotalSL,U(1.5),dSH,1,nFlag,0);
	bm8.setColor(2);	bm8.setHsbId("138");	bm8.setType(_kStud);
	bm8.assignToElementGroup(el,true,0,'Z');bm8.setModule(sElNr+dModule);
	arbmToSub.append(bm7);
}

_Pt0 = ptVeryBot;



for (int i=0; i<arbmToSub.length();i++){
	arbmToSub[i].addTool(bd1);
}

Point3d ptMark1 = ptcut-dSH*0.5*el.vecZ();ptMark1.vis(3);//ptVeryTop-vecXX*ctWidth-vecYY*cutHeigth;ptcut.vis(1);
Point3d ptMark2 = ptMark1+dSH*el.vecZ();ptMark2.vis(3);
Point3d ptMark3 = ptMark1+ctWidth*vecXX;ptMark3.vis(3);
Point3d ptMark4 = ptMark2+ctWidth*vecXX;ptMark4.vis(3);

Display dp(nColor);
PLine plX1(ptMark2,ptMark3);
PLine plX2(ptMark1,ptMark4);
dp.draw(plX1);
dp.draw(plX2);

//Applying NC
PLine plFront(el.vecZ());
PLine plBack(el.vecZ());

plFront.addVertex(ptMark4);
plFront.addVertex(ptMark2);
plFront.addVertex(ptMark2+el.vecY()*cutHeigth*nType);

plBack.addVertex(ptMark3);
plBack.addVertex(ptMark1);
plBack.addVertex(ptMark1+el.vecY()*cutHeigth*nType);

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
begin 644 pckt.jpg
M_]C_X``02D9)1@`!`@$`%@`6``#_X11O17AI9@``34T`*@````@`!P$2``,`
M```!``$```$:``4````!````8@$;``4````!````:@$H``,````!``(```$Q
M``(````4````<@$R``(````4````AH=I``0````!````G````,@````6````
M`0```!8````!061O8F4@4&AO=&]S:&]P(#<N,``R,#`U.C`W.C(R(#$S.C(U
M.C`S``````.@`0`#`````?__``"@`@`$`````0```3B@`P`$`````0```/P`
M````````!@$#``,````!``8```$:``4````!```!%@$;``4````!```!'@$H
M``,````!``(```(!``0````!```!)@("``0````!```300````````!(````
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
MV@`,`P$``A$#$0`_`-#(R<?%K-V3:VFN8WO,`GG:W]]W]55*_K!T2U^QF=6'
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
M```````!`#A"24T$"@```````0``.$))32<0```````*``$``````````3A"
M24T#]0``````2``O9F8``0!L9F8`!@```````0`O9F8``0"AF9H`!@``````
M`0`R`````0!:````!@```````0`U`````0`M````!@```````3A"24T#^```
M````<```_____________________________P/H`````/______________
M______________\#Z`````#_____________________________`^@`````
M_____________________________P/H```X0DE-!`````````(``#A"24T$
M`@```````@``.$))300(```````0`````0```D````)``````#A"24T$'@``
M````!``````X0DE-!!H``````ST````&``````````````#\```!.`````0`
M4`!C`&L`=`````$``````````````````````````0`````````````!.```
M`/P``````````````````````0`````````````````````````0`````0``
M`````&YU;&P````"````!F)O=6YD<T]B:F,````!````````4F-T,0````0`
M````5&]P(&QO;F<``````````$QE9G1L;VYG``````````!"=&]M;&]N9P``
M`/P`````4F=H=&QO;F<```$X````!G-L:6-E<U9L3',````!3V)J8P````$`
M``````5S;&EC90```!(````'<VQI8V5)1&QO;F<`````````!V=R;W5P241L
M;VYG``````````9O<FEG:6YE;G5M````#$53;&EC94]R:6=I;@````UA=71O
M1V5N97)A=&5D`````%1Y<&5E;G5M````"D53;&EC951Y<&4`````26UG(```
M``9B;W5N9'-/8FIC`````0```````%)C=#$````$`````%1O<"!L;VYG````
M``````!,969T;&]N9P``````````0G1O;6QO;F<```#\`````%)G:'1L;VYG
M```!.`````-U<FQ415A4`````0```````&YU;&Q415A4`````0```````$US
M9V5415A4`````0``````!F%L=%1A9U1%6%0````!```````.8V5L;%1E>'1)
M<TA434QB;V]L`0````AC96QL5&5X=%1%6%0````!```````):&]R>D%L:6=N
M96YU;0````]%4VQI8V5(;W)Z06QI9VX````'9&5F875L=`````EV97)T06QI
M9VYE;G5M````#T53;&EC959E<G1!;&EG;@````=D969A=6QT````"V)G0V]L
M;W)4>7!E96YU;0```!%%4VQI8V5"1T-O;&]R5'EP90````!.;VYE````"71O
M<$]U='-E=&QO;F<`````````"FQE9G1/=71S971L;VYG``````````QB;W1T
M;VU/=71S971L;VYG``````````MR:6=H=$]U='-E=&QO;F<``````#A"24T$
M$0```````0$`.$))3004```````$````"SA"24T$#``````370````$```"`
M````9P```8```)J````300`8``'_V/_@`!!*1DE&``$"`0!(`$@``/_M``Q!
M9&]B95]#30`"_^X`#D%D;V)E`&2``````?_;`(0`#`@("`D(#`D)#!$+"@L1
M%0\,#`\5&!,3%1,3&!$,#`P,#`P1#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,
M#`P,#`$-"PL-#@T0#@X0%`X.#A04#@X.#A01#`P,#`P1$0P,#`P,#!$,#`P,
M#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,_\``$0@`9P"``P$B``(1`0,1`?_=
M``0`"/_$`3\```$%`0$!`0$!``````````,``0($!08'"`D*"P$``04!`0$!
M`0$``````````0`"`P0%!@<("0H+$``!!`$#`@0"!0<&"`4###,!``(1`P0A
M$C$%05%A$R)Q@3(&%)&AL4(C)!52P6(S-'*"T4,')9)3\.'Q8W,U%J*R@R9$
MDU1D1<*C=#87TE7B9?*SA,/3=>/S1B>4I(6TE<34Y/2EM<75Y?569G:&EJ:V
MQM;F]C='5V=WAY>GM\?7Y_<1``("`0($!`,$!08'!P8%-0$``A$#(3$2!$%1
M87$B$P4R@9$4H;%"(\%2T?`S)&+A<H*20U,58W,T\24&%J*R@P<F-<+21)-4
MHQ=D154V=&7B\K.$P]-UX_-&E*2%M)7$U.3TI;7%U>7U5F9VAI:FML;6YO8G
M-T=79W>'EZ>WQ__:``P#`0`"$0,1`#\`T,C)Q\6LW9-K::YC>\P">=K?WW?U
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
M8F4N8V]M+WAA<"\Q+C`O`#P_>'!A8VME="!B96=I;CTG[[N_)R!I9#TG5S5-
M,$UP0V5H:4AZ<F53>DY48WIK8SED)S\^"CP_861O8F4M>&%P+69I;'1E<G,@
M97-C/2)#4B(_/@H\>#IX87!M971A('AM;&YS.G@])V%D;V)E.FYS.FUE=&$O
M)R!X.GAA<'1K/2=835`@=&]O;&MI="`R+C@N,BTS,RP@9G)A;65W;W)K(#$N
M-2<^"CQR9&8Z4D1&('AM;&YS.G)D9CTG:'1T<#HO+W=W=RYW,RYO<F<O,3DY
M.2\P,B\R,BUR9&8M<WEN=&%X+6YS(R<@>&UL;G,Z:5@])VAT='`Z+R]N<RYA
M9&]B92YC;VTO:5@O,2XP+R<^"@H@/')D9CI$97-C<FEP=&EO;B!A8F]U=#TG
M=75I9#HX830Y-C)D,"UF860U+3$Q9#DM8F%E,"UD8F5B8F8Q965A,C@G"B`@
M>&UL;G,Z>&%P34T])VAT='`Z+R]N<RYA9&]B92YC;VTO>&%P+S$N,"]M;2\G
M/@H@(#QX87!-33I$;V-U;65N=$E$/F%D;V)E.F1O8VED.G!H;W1O<VAO<#HP
M,F5B,#4S-2UF860P+3$Q9#DM8F%E,"UD8F5B8F8Q965A,C@\+WAA<$U-.D1O
M8W5M96YT240^"B`\+W)D9CI$97-C<FEP=&EO;CX*"CPO<F1F.E)$1CX*/"]X
M.GAA<&UE=&$^"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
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
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@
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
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
`
end
22860




#End
