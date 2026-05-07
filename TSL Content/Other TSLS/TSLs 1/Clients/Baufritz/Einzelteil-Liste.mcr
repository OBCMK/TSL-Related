#Version 6
#BeginDescription
Version 1.1   30.03.2004   th@hsb-systems.de
   Spalten Name und Information ergänzt
Version 1.0   30.03.2004   th@hsb-systems.de
   erzeugt eine Stückliste aller Stäbe, die nicht einem Element zugeordnet sind

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
//U(1,"mm");
setExecutionLoops(2);

PropString strDimStyle(0,"HSB10","Dim style");
PropString propHeader(3,dwgName(),"BOM Header");
PropInt nColorIndex(1,11,"Color");


if(_bOnInsert) {
	//showDialogOnce();
	String sMsgTxt;
	sMsgTxt = T("Select beams") + "," + T("<ESC> to cancel");
	while (1){

   		PrEntity ssE(sMsgTxt,Beam());
    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++)
					_Beam.append( (Beam)ents[i]);
    		}//end if
    		else {// no proper selection
    			break; // out of infinite while
			}//end else

    }// end while
	_Pt0 = Point3d(U(270000),U(80000),U(0));//das ist der Einfügepunkt
	return;
}

Display dp(-1); // use color of entity for frame
dp.dimStyle(strDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
double dCH = dp.textHeightForStyle("O",strDimStyle); // character height
double dCW =  dp.textLengthForStyle("Een neu tekst.",strDimStyle)/10; // character width
if (_bOnDebug) {
	// draw the scriptname at insert point
	dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}


// build lists of items to display
int nLunit = 2; // architectural (only used for beam length)
int nPrec = 1; // precision (only used for beam length)
int nNum = 0; // number of different items; make sure nNum is always the size of the arrays
int arCount[0]; // counter of equal
String arW[0]; // width
String arL[0]; // length or height
int arPos[0]; // posnum
String arH[0]; // height
String arM[0]; // material
String arLabel[0];//label
String arSubLabel[0];//sublabel
String arName[0];//Name
String arInfo[0];//Info

// collect the items
{ // beams
  Beam arBeam[0];
  for (int i = 0; i < _Beam.length(); i++)
	if (!_Beam[i].element().bIsValid())
		arBeam.append(_Beam[i]);

  for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bNew = TRUE;
    Beam bm = arBeam[i];
    for (int l=0; l<nNum; l++) {
      String strTim = String(bm.material());
      String strLength; strLength.formatUnit(bm.solidLength(),nLunit,nPrec);
      String strWidth; strWidth.formatUnit(bm.dW(),strDimStyle);
      String strHeight; strHeight.formatUnit(bm.dH(),strDimStyle);
      String strLabel =String(bm.label());
		String strSubLabel =String(bm.subLabel());
		String strName =String(bm.name());
		String strInfo =String(bm.information());

      if (strTim=="") strTim = T("Timber");
      if ( (strHeight==arH[l])
           && (bm.posnum()==arPos[l])
           && (strWidth==arW[l])
           && (strLength==arL[l])
           && (String(strTim)==arM[l])
			  && (strLabel ==arLabel[l])
			  && (strSubLabel ==arSubLabel[l])
			  && (strInfo ==arInfo[l])
			  && (strName ==arName[l])
           ) {
        bNew = FALSE;
        arCount[l]++;
        break; // out of inner for loop, we have found the equal one
      }
    }
    if (bNew) { // a new item for the list is found
      String strTim = String(bm.material());
      String strLength; strLength.formatUnit(bm.solidLength(),nLunit,nPrec);
      String strWidth; strWidth.formatUnit(bm.dW(),strDimStyle);
      String strHeight; strHeight.formatUnit(bm.dH(),strDimStyle);
      String strLabel =bm.label();
		String strSubLabel =bm.subLabel();
		String strName =String(bm.name());
		String strInfo =String(bm.information());

      if (strTim=="") strTim = T("Timber");
      arCount.append(1);
      arW.append(strWidth);
      arL.append(strLength);
      arPos.append(bm.posnum());
      arH.append(strHeight);
      arM.append(strTim);
		arLabel.append(strLabel);
		arSubLabel.append(strSubLabel);
		arName.append(strName);
		arInfo.append(strInfo);

      nNum++;
    }
  }
}

Point3d p0 = _Pt0;
Vector3d vx,vy,vz;
vx = _XW;
vy = _YW;
vz = _ZW;


// here is the time to sort

// bubble sort on posnum
int nD;
String sD;
for (int b1=1; b1<nNum; b1++) {
  int lb1 = b1;
  for (int b2 = b1-1; b2>=0; b2--) {
    if (arPos[lb1]<arPos[b2]) {
      nD = arPos[b2]; arPos[b2] = arPos[lb1];  arPos[lb1] = nD;
      nD = arCount[b2]; arCount[b2] = arCount[lb1];  arCount[lb1] = nD;
      sD = arName[b2]; arName[b2] = arName[lb1];  arName[lb1] = sD;
      sD = arW[b2]; arW[b2] = arW[lb1];  arW[lb1] = sD;
      sD = arH[b2]; arH[b2] = arH[lb1];  arH[lb1] = sD;
      sD = arL[b2]; arL[b2] = arL[lb1];  arL[lb1] = sD;
      sD = arM[b2]; arM[b2] = arM[lb1];  arM[lb1] = sD;
      sD = arLabel[b2]; arLabel[b2] = arLabel[lb1];  arLabel[lb1] = sD;
      sD = arInfo[b2]; arInfo[b2] = arInfo[lb1];  arInfo[lb1] = sD;
      sD = arSubLabel[b2]; arSubLabel[b2] = arSubLabel[lb1];  arSubLabel[lb1] = sD;
      lb1=b2;
    }
  }
}

// make lists to display
String arL0[] = {T("Number")};
String arL1[] = {T("Qty")};
String arL2[] = {T("Name")};
String arL3[] = {T("Width")};
String arL4[] = {T("Height")};
String arL5[] = {T("Length")};
String arL6[] = {T("Material")};
String arL7[] = {T("Label")};
String arL8[] = {T("Information")};
String arL9[] = {T("Sublabel")};

for (int l=0; l<nNum; l++) {
  int nD = arPos[l];
  if (nD<0)  arL0.append("");
  else if (nD<10) arL0.append("00" + String(nD));
  else if (nD<100) arL0.append("0" + String(nD));
  else arL0.append(String(nD));
  arL1.append(String(arCount[l]));
  arL2.append(arName[l]);
  arL3.append(arW[l]);
  arL4.append(arH[l]);
  arL5.append(arL[l]);
  arL6.append(arM[l]);
  arL7.append(arLabel[l]);
  arL8.append(arInfo[l]);
  arL9.append(arSubLabel[l]);

}
nNum++; // added the labels

// find out colomn widths
int nW0 = 0,nW1 = 0,nW2 = 0,nW3 = 0,nW4 = 0,nW5 = 0,nW6 = 0, nW7 = 0, nW8 = 0, nW9 = 0;
for (int l=0; l<nNum; l++) {
  if (nW0<arL0[l].length()) nW0 = arL0[l].length();
  if (nW1<arL1[l].length()) nW1 = arL1[l].length();
  if (nW2<arL2[l].length()) nW2 = arL2[l].length();
  if (nW3<arL3[l].length()) nW3 = arL3[l].length();
  if (nW4<arL4[l].length()) nW4 = arL4[l].length();
  if (nW5<arL5[l].length()) nW5 = arL5[l].length();
  if (nW6<arL6[l].length()) nW6 = arL6[l].length();
  if (nW7<arL7[l].length()) nW7 = arL7[l].length();
  if (nW8<arL8[l].length()) nW8 = arL8[l].length();
  if (nW9<arL9[l].length()) nW9 = arL9[l].length();
}

if (_bOnDebug) {
  reportMessage("\n");
  for (int l=0; l<nNum; l++) {
    reportMessage("\n");
    reportMessage(arL0[l] + " " );
    reportMessage(arL1[l] + " " );
    reportMessage(arL2[l] + " " );
    reportMessage(arL3[l] + " " );
    reportMessage(arL4[l] + " " );
    reportMessage(arL5[l] + " " );
    reportMessage(arL6[l] + " " );
    reportMessage(arL7[l] + " " );
    reportMessage(arL8[l] + " " );
    reportMessage(arL9[l] + " " );
  }
  reportMessage("\n");
}

// ------- Draw outher border -------------

// calculate the total border width and height

int nWH = propHeader.length() + 2; // header width in number of characters
int nWC = (nW0 + nW1 + nW2 + nW3 + nW4 + nW5 + nW6 + nW7 + nW8+ nW9+ 22); // coloms width in number of characters
int nWT = (nWH<nWC)?nWC:nWH; // total table width
double dWT = nWT*dCW;
double dHT = 2*nNum*dCH + 4*dCH; // 4 is the height of the header
Point3d ptLL = _Pt0 - dHT*_YW;
Point3d ptUR = _Pt0 + dWT*_XW;
Point3d ptLR( ptUR.X(), ptLL.Y(), 0 );
Point3d ptUL( ptLL.X(), ptUR.Y(), 0 );
PLine plBorder(ptLL,ptLR,ptUR,ptUL);
plBorder.addVertex(ptLL);

dp.draw(plBorder);

// ------- Draw header -------------

Point3d ptL0 = ptUL; // start from upper left

Point3d pt = ptL0 + dCW*_XW - dCH*_YW; 	
pt.vis(); 
dp.color(nColorIndex);
dp.draw(propHeader,pt,_XW,_YW,1,-1);
dp.color(-1);
Point3d ptHL = ptL0 - 3*dCH*_YW;
PLine plHeaderLine(ptHL, ptHL + dWT*_XW ); 
dp.draw(plHeaderLine);

// ------- Draw inner vertical lines -------------
// calculate the total border width and height
Point3d ptT = ptHL;

Point3d ptB = ptLL;
PLine plLineV(ptT,ptB);
Vector3d vecMove(0,0,0);
vecMove = 2*dCW*_XW + nW0*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW1*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 1*dCW*_XW + nW2*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW3*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW4*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW5*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW6*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW7*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
vecMove = 2*dCW*_XW + nW8*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);
//vecMove = 2*dCW*_XW + nW9*dCW*_XW; plLineV.transformBy(vecMove); dp.draw(plLineV);


// ------- Draw text -------------
ptL0 = ptUL - 4*dCH*_YW; // start from upper left, subtract header
for (int l=0; l<nNum; l++) { // loop over each line.
	if (l==0){
		dp.color(nColorIndex);
		
  }
  else dp.color(-1);

  Point3d ptL = ptL0 - 2*dCH*l*_YW;
  Point3d pt = ptL;

  /* 
  // right alignment
  pt = pt + 1*dCW*_XW + nW0*dCW*_XW; 	pt.vis(); dp.draw(arL0[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW1*dCW*_XW; 	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW2*dCW*_XW; 	pt.vis(); dp.draw(arL2[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW3*dCW*_XW; 	pt.vis(); dp.draw(arL3[l],pt,_XW,_YW,-1,-1);
  pt = pt + 2*dCW*_XW + nW4*dCW*_XW; 	pt.vis(); dp.draw(arL4[l],pt,_XW,_YW,-1,-1); 
  pt = pt + 2*dCW*_XW + nW5*dCW*_XW; 	pt.vis(); dp.draw(arL5[l],pt,_XW,_YW,-1,-1); 

  */

  // horizontal line.
  if (l!=0) {
    Point3d ptLn = ptL + 0.4*dCH*_YW;
    PLine plLineH(ptLn, ptLn + dWT*_XW ); 
    dp.draw(plLineH);
  }

  // left alignment
  pt = pt + 1*dCW*_XW + nW0*dCW*_XW; 	pt.vis(); dp.draw(arL0[l],pt,_XW,_YW,-1,-1); // right
  pt = pt + 2*dCW*_XW ;	pt.vis(); dp.draw(arL1[l],pt,_XW,_YW,1,-1); // left

  pt = pt + 2*dCW*_XW + nW1*dCW*_XW; 	pt.vis(); dp.draw(arL2[l],pt,_XW,_YW,1,-1);
  pt = pt + 2 *dCW*_XW + nW2*dCW*_XW; 	pt.vis(); dp.draw(arL3[l],pt,_XW,_YW,1 ,-1);
  pt = pt + 2 *dCW*_XW + nW3*dCW*_XW; 	pt.vis(); dp.draw(arL4[l],pt,_XW,_YW,1 ,-1); 
  pt = pt + 2 *dCW*_XW + nW4*dCW*_XW; 	pt.vis(); dp.draw(arL5[l],pt,_XW,_YW,1 ,-1); 
  pt = pt + 2*dCW*_XW + nW5*dCW*_XW; 	pt.vis(); dp.draw(arL6[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*dCW*_XW + nW6*dCW*_XW; 	pt.vis(); dp.draw(arL7[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*dCW*_XW + nW7*dCW*_XW; 	pt.vis(); dp.draw(arL8[l],pt,_XW,_YW,1,-1); 
  pt = pt + 2*dCW*_XW + nW8*dCW*_XW; 	pt.vis(); dp.draw(arL9[l],pt,_XW,_YW,1,-1); 
}

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`QI%5MISG&>%)_E0`GFK
MZ/\`]\'_``H`/-7T?_O@_P"%`!YJ^C_]\'_"@`\U?1_^^#_A0`>:OH__`'P?
M\*`#S5]'_P"^#_A0`>:OH_\`WP?\*`#S5]'_`.^#_A0`>:OH_P#WP?\`"@`\
MU?1_^^#_`(4`'FKZ/_WP?\*`#S5]'_[X/^%`!YJ^C_\`?!_PH`/-7T?_`+X/
M^%`!YJ^C_P#?!_PH`/-7T?\`[X/^%`!YJ^C_`/?!_P`*`#S5]'_[X/\`A0`>
M:OH__?!_PH`/-7T?_O@_X4`'FKZ/_P!\'_"@`\U?1_\`O@_X4`'FKZ/_`-\'
M_"@`\U?1_P#O@_X4`'FKZ/\`]\'_``H`/-7T?_O@_P"%`!YJ^C_]\'_"@`\U
M?1_^^#_A0`>:OH__`'P?\*`#S5]'_P"^#_A0`>:OH_\`WP?\*`#S5]'_`.^#
M_A0`>:OH_P#WP?\`"@`\U?1_^^#_`(4`'FKZ/_WP?\*`#S5]'_[X/^%`!YJ^
MC_\`?!_PH`DH`*`"@`H`*`"@`H`C'^O;_='\S0!)0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`1C_7M_NC^9H`>W3/I0-"9QD]>U`>09.#G&<XH"
MR$.<=N"*0Q],D0T`"_='TH&]Q:!#5Z?B:!L=0(*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(Q_
MKV_W1_,T`24`)@8QVH'<3;A2.30%]0`.#GUS0#8N3_=-``"?0T`)TX`)Q0&X
MH)]#0``8H$+0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`1_\`+9L?W1_6@!_S>@_.@>@?-Z#\
MZ`T#YO0?G0&@?-Z#\Z`T#YO0?G0&@?-Z#\Z`T#YO0?G0&@A)`S@?G0&@OS>@
M_.@-`^;T'YT!H'S>@_.@-`^;T'YT!H'S>@_.@-!,GG@<>]`:"_-Z#\Z`T#YO
M0?G0&@?-Z#\Z`T#YO0?G0&@?-Z#\Z`T#YO0?G0&@?-Z#\Z`T$)([#\Z`T%^;
MT'YT!H'S>@_.@-`^;T'YT!H'S>@_.@-`^;T'YT!H'S>@_.@-!`2>P_.@-!?F
M]!^=`:!\WH/SH#0/F]!^=`:!\WH/SH#0/F]!^=`:!\WH/SH#0/F]!^=`:!\W
MH/SH#06@04`%`!0`4`%`!0!&/]>W^Z/YF@"2@`H`*`"@`H`*`"@!&^Z?I0-;
MBT"$R,XSS0`M`!0`4`(.K?6@;`D#J<4"%H`*`$S0`M`!0`4`(W3\10-"T"$S
M0`9'K0`M`!0`4`(O3\30-BT""@`H`*`$S0`M`!0`4`%`!0`4`%`!0`4`%`$8
M_P!>W^Z/YF@"2@!K<KCW%`T)G!/J,9I#M^HI)Y^H%,0TDX.3G@TA_P#`%)(R
M,YZ8H#0/FX!XYIAH*WW#]*!+<=0(9V_X%_6D5_D*?OCGM3%T`$[L?Y_S_A0`
MZ@0@ZM]:!L0YW#'I0'009P!G'!I#%R=W':F+2PAY7\?ZTA]?Z["DG.!DXIBT
M'4""@!&Z?B*!H6@0P9PG^>U(I]1,_+]030'4<25SSGC-,6X+GG.?QH!CJ!"+
MT_$T#8?Q'Z"@.@F3NX[4!I8,G).>^,4`&3D<]\8H`3'R]>_]:0^O]=ARYY!Y
MP:8F+0(*`"@`H`*`"@`H`*`"@"/.)F)X^4?UH"P_<OJ/SH'9B;E]1^=`68;E
M]10%F&5'<4!J&5]10%F&4_V:`U`%1T(H#4&8;3R.GK0"3N+N7U'YT!9B$H>N
MV@-0W+ZC\Z`LP!&2=PH"S%W+ZC\Z`LQ`PR>1U]:`LP)4]2#0&H;E]10%F&4S
MG*YH#4-R^HH"S`E#U*F@-1=R^H_.@+,-R^H_.@+,1F&.HZCO0"3%W+ZC\Z`L
MQ-R^HH"S#*>JT!J&Y?44!9@"HZ$"@-1=R^H_.@+,16&.HZGO0#3`E#U*F@-0
MRN<Y%`:AN7U%`68GR[LY6D/47<OJ*8K,-R^H_.@+,7<OJ/SH"S#<OJ/SH"S%
MH$%`!0`4`%`!0`4`1C_7M_NC^9H`DH`*`"@`H`*`"@`H`1ONGZ4#6XM`A`<D
MB@8M`@H`*`$'5OK0-@3B@$&>>E`"`Y/3Z4!8=0(*`"@`H`1NGXB@:%H$-SS@
MXZ9ZT#L*#GJ,4`T+0(*`"@!%Z?B:!L">0/6@!-WMWQ0%@W>W.<=:`L&XG&!U
M]Z`L+G(R*!`#G/M0-BT""@`H`*`"@`H`*`"@`H`C'^O;_='\S0!)0`4`%`!0
M`4`%`!0`C?=/TH&MQ:!"?Q$^U`^@M`@H`*`$'5OK0-@>1^-`(3G=R/I0'0%!
MS].*`8Z@04`%`!0`C=/Q%`T+0(;C)Z8XH'<%SU(Q0#'4""@`H`1>GXF@;`]1
M]:`$QUR.]`";>!QGG)H'<,':..>W/2D%]1W08QD8IB$48SQCVH!CJ!!0`4`%
M`!0`4`%`!0`4`1_\MFQ_=']:`'_-Z#\Z!Z!\WH/SH#0/F]!^=`:!\WH/SH#0
M/F]!^=`:!\WH/SH#0/F]!^=`:"-G:>!T]:`5KB_-Z#\Z`T#YO0?G0&@?-Z#\
MZ`T#YO0?G0&@?-Z#\Z`T$&<G@=?6@-!?F]!^=`:!\WH/SH#0/F]!^=`:!\WH
M/SH#0/F]!^=`:!\WH/SH#0/F]!^=`:"-G'0=1WH!6%^;T'YT!H'S>@_.@-`^
M;T'YT!H'S>@_.@-`^;T'YT!H'S>@_.@-!%SCH.I[T`["_-Z#\Z`T#YO0?G0&
M@?-Z#\Z`T#YO0?G0&@?-Z#\Z`T#YO0?G0&@?-Z#\Z`T#YO0?G0&@M`@H`*`"
M@`H`*`"@",?Z]O\`='\S0!)0`4`%`!0`4`%`!0`C?=/TH&MQ:!#1]X_2@?0=
M0(*`"@!!U;ZT#8C=!]10"#`W<?B:`OH(O4>XYH&Q]!(4`%`!0`C=/Q%`T+0(
M8%&3CTQF@JX8P#C@?YYI`*O&0.@IB8Z@04`(O3\30-B'[R_6@$(!@;<`''6D
M._44=QC!/I3$"CJ1T[4`Q!U![DD4ACZ9(4`%`!0`4`%`!0`4`%`!0!&/]>W^
MZ/YF@"2@`H`*`"@`H`*`"@!&^Z?I0-;BT"$[YH`6@`H`*`$'5OK0-AUH$&!G
M/]:!W``"@5Q:`"@`H`*`$;I^(H&A:!"!0/7\Z!W#:,8[4!<`,4"%H`*`$7I^
M)H&PH$&T>_YT#N&T4!<``.G\Z`N&!G-`KBT`%`!0`4`%`!0`4`%`!0`4`1XS
M,P//RC^M`7'[5]!^5`[L-J^@_*@+L-J^@_*@+L-J^@_*@+L-J^@_*@+L-J^@
M_*@+L-J^@_*@+L1E&T\#IZ4`F[B[5]!^5`78@"DD8''M0&HNU?0?E0%V&U?0
M?E0%V&U?0?E0%V(%&3P.OI0%V!"CL/RH#4,+G&W]*`U`!2?NC\J`U%VKZ#\J
M`NPVKZ#\J`NPVKZ#\J`NPVKZ#\J`NQ&48Z#J.U`)L7:OH/RH"[&X7/W?TH'J
M'RX/RXP,]*0:]Q0%/\(_*F*[%VKZ#\J`NPVKZ#\J`NQ%48Z#J>U`-L,+D#`Y
M]J`U$^7^[VSTI#U%PN"2N,>U,6O<`%/\./PH#4,+G&T?E0&HNU?0?E0%V&U?
M0?E0%V&U?0?E0%V+0(*`"@`H`*`"@`H`C'^O;_='\S0!)0`4`%`!0`4`%`!0
M`C?=/TH&MQ:!"?Q'Z4#Z"T""@`H`0=6^M`V#=/Q%`(3.6[\>U`=`7J/88H!C
MJ!!0`4`%`"-T_$4#0M`AH.23S^5`Q.H)[]:!CAW/K0)BT""@!%Z?B:!L#U'U
MH`8H]0>AS2&QPY)'.,=Z8@&>2<T`P'7'H<T`.H$%`!0`4`%`!0`4`%`!0`4`
M1])F[_*/ZT`/R?[IH'8,G^Z:`L&3_=-`6#)_NF@+!D_W30%@R?[IH"P9/]TT
M!81B=I^4]*`6XN3_`'30%@R?[IH"P9/]TT!8,G^Z:`L&3_=-`6$!.3\IZT`+
MD_W30%@R?[IH"P9/]TT!8,G^Z:`L&3_=-`6#)_NF@+!D_P!TT!81B<?=/44`
MA<G^Z:`L&3_=-`6#)_NF@+!D_P!TT!8,G^Z:`L&3_=-`6$4G'W3U-`,7)_NF
M@+!D_P!TT!8,G^Z:`L&3_=-`6#)_NF@+!D_W30%@R?[IH"P9/]TT!86@04`%
M`!0`4`%`!0!&/]>W^Z/YF@"2@`H`*`"@!#V'K0-#>H`R1UYI#\Q<Y4'VIBZ@
MWW#GTH!;CJ!#1]X\T#Z#J!!0`4`(.K?6@;$;MSWH!!CYNIH#H"GD>XS0#'4"
M"@`H`*`$;I^(H&A:!#0#D\GI0,3H#@GTYI#%7C(ZXIB8Z@04`(O3\30-C7SR
M<GIQBD-"GKG/0XQ3$!X(Q_\`6H!!CYNIH#H#=_89H!#J!!0`4`%`!0`4`%`!
M0`4`%`$8_P!>W^Z/YF@"2@`H`*`"@!",B@`V\#F@=PV],'&*`N(WW#]*`6XZ
M@0F.<T`+0`4`%`"#JWUH&P(S0(`,'.30.X`8-`7%H$%`!0`4`(W3\10-"T"$
M`QW-`[B;>,9..E`7%`Q0(6@`H`1>GXF@;`C/>@0$9.:!W`C)ZGZ4!<`,'.30
M%P*Y[_7WH"XM`@H`*`"@`H`*`"@`H`*`"@"/K,W^Z/ZT!<?M'O\`G0.X;1[_
M`)T!<-H]_P`Z`N&T>_YT!<0@`=_S-`7#C`.3S[F@-0P..3S[T`#*-IZ]/6@$
M]1=H]_SH"XF!G&3^=`"[1[_G0%PVCW_.@+AM'O\`G0%Q`HR>O7UH"X$`>OYF
M@-0^7CD\^YH#47:/?\Z`N&T>_P"=`7#:/?\`.@+AM'O^=`7#:/?\Z`N(RC'?
MJ.]`)B[1[_G0%Q/E]3^9H#40;2,Y/YF@>HH`/K^9H%<7:/?\Z`N&T>_YT!<1
M5&._4]Z`;`[1US^9H#4/ESC)_,T!J&!G&3^9H#4,#.,G/U-`:@0!U)_,T!J+
MM'O^=`7#:/?\Z`N&T>_YT!<6@04`%`!0`4`%`!0!&/\`7M_NC^9H`DH`*`"@
M`H`:W&#V!H&A`<8)Z<TAARH!QT%`;_>*WW#]*8EN.H$-'WC]/\:!]!U`@H`*
M`$'5OK0-@WW30"&MQD>HP*0T/IDA0`4`%`!0`C=/Q%`T+0(:""<Y'%`["9R"
M1S[4A["KR21TIB8Z@04`(O3\30-@W8>IH!#2.>#U(.*!H,X8X/?I2#H`ZX[@
MF@`8]?<<4`A],D*`"@`H`*`"@`H`*`"@`H`CZ3-_NC^M`6'[A[_E0.P;A[_E
M0%@W#W_*@+!N'O\`E0%@W#W_`"H"P;A[_E0%@W#W_*@+",PVGKT]*`2U%W#W
M_*@+!N'O^5`6#</?\J`L&X>_Y4!8-P]_RH"P@89/7KZ4!87</?\`*@+!N'O^
M5`6#</?\J`L&X>_Y4!8-P]_RH"P;A[_E0%@W#W_*@+",PQWZCM0"0NX>_P"5
M`6#</?\`*@+!N'O^5`6#</?\J`L&X>_Y4!8-P]_RH"PBL,=^I[4`T+N'O^5`
M6#</?\J`L&X>_P"5`6#</?\`*@+!N'O^5`6#</?\J`L&X>_Y4!8-P]_RH"PM
M`@H`*`"@`H`*`"@",?Z]O]T?S-`$E`!0`4`%`"-Z#J:!H3)P!GG.,T`)D\<X
M]<4#L*WW#]*!+<=0(09W'-`^@M`@H`*`$'5OK0-@V1C'K0"$YW=>O:@-+`"<
M_49H!CJ!!0`4`%`"-T_$4#0M`AHW9ZYXH'H&2,\YH`49Z'DB@&+0(*`$7I^)
MH&Q&SU!H!6`DY]AQ0`A;YNO?&*!V%!.?8G%`@8GG'89^M`(=0(*`"@`H`*`"
M@`H`*`"@`H`C'^O;_='\S0!)0`4`%`!0`A&1QUH&A,<<=>M`7%P0.#^E`"$8
M0CVH!;CJ!"8YS0`M`!0`4`(.K?6@;`C-`@`.2<_I0,0#!_E0#8Z@04`%`!0`
MC=/Q%`T+0(:`1W'Y4##!VX)H"^HH&.O4T`Q:!!0`B]/Q-`V!!SD']*`$(Y]J
M`N*1D^U`A,<]>*!W`C/?J,&@+CJ!!0`4`%`!0`4`%`!0`4`%`$?69NWRC^M`
M#\'^\:!W#!_O&@+A@_WC0%PP?[QH"XA&.K']*`#MG?\`RH#Y!VSN./PH`&!V
MGYCTH!;BX/\`>-`7$[XW\_A0'R%P?[QH"X8/]XT!<,'^\:`N(`<GYCUH`,?[
M1H`.^-QS^%`!UZ,?TH`7!_O&@+A@_P!XT!<,'^\:`N&#_>-`7$8''WCU%`(7
M!_O&@+B?\"/Z4`';._C\*`^0N#_>-`7#!_O&@+A@_P!XT!<10<?>/4T`P/'5
M\?E0'R#OC?\`RH#Y!WQOY_"@/D'?&_\`E0'R#IU8_I0`N#_>-`7#!_O&@+A@
M_P!XT!<6@04`%`!0`4`%`!0!&/\`7M_NC^9H`DH`*`"@`H`1NWIF@:&CM]3_
M`%H&'.%QCIWI`*3E"?:F+J.H$-QSQVH&.H$%`!0`@ZM]:!L1N@^HH!!U/TH`
M1>H^AH&Q]!(4`%`!0`C=/Q%`T+0(:,#/'>@88P1G_)H`5?NCZ4`]Q:!!0`B]
M/Q-`V(W/'K0"`C)Q^)H`.0?8F@`Y!`XP:`W$;^+Z4#7ZCZ"0H`*`"@`H`*`"
M@`H`*`"@"/.)F)X^4?UH"P_<OJ/SH'9AN7U'YT!9AN7U'YT!9AN7U'YT!9B%
ME/4B@+,,KC&10&H90]2M`:@S#:>1T]:`2=Q=R^H_.@+,3*9SE<T!J+N7U'YT
M!9AN7U'YT!9AN7U'YT!9B!AD\CKZT!9AN7U'YT!9AE,YRN:`U#*CH10%F+N7
MU'YT!9AN7U'YT!9AN7U'YT!9AN7U'YT!9B,PQU'4=Z`28NY?4?G0%F(2IZD4
M!J&4QC*XH#47<OJ/SH"S#<OJ/SH"S#<OJ/SH"S$5ACJ.I[T`TP)0]2IH#4,I
MG.5S0&H97.<C-`:AE<YR*`U#*^HXH#47<OJ/SH"S#<OJ/SH"S#<OJ/SH"S%H
M$%`!0`4`%`!0`4`1C_7M_NC^9H`DH`*`"@`H`*`&@D_B,B@;09..V:`L!.4)
M]J`6XZ@0@/)%`Q:!!0`4`(.K?6@;`G%`(3)W<XQ0&@`Y/\J`L.H$%`!0`4`(
MW3\10-"T"&@MW`Z9H'H&2,YQQZ4!852>_44`Q:!!0`B]/Q-`V!/(%`"`\XR#
M]*`L&XX/'(H"P9.3Z9Q0%A23T'7WH!`#D9H$+0`4`%`!0`4`%`!0`4`%`$8_
MU[?[H_F:`)*`"@`H`*`"@!J@CKV&!0-A@CD#G)H`",(1[4!U'4"$_B)]J!]!
M:!!0`4`(.K?6@;`\C\:`0@SN.10'0`#GGMP*`8Z@04`%`!0`C=/Q%`T+0(:,
M\Y!H&P`)4\8-`=15SU/!-`,6@04`(O3\30-@>H^M`"#ELXQQ0'0"#AO>@.P$
M9/0?6@+@<YSB@!0,`"@0M`!0`4`%`!0`4`%`!0`4`1_\MFQ_=']:`'_-ZC\J
M!Z!\WJ/RH#0/F]1^5`:!\WJ/RH#0/F]1^5`:!\WJ/RH#0/F]1^5`:"-G:>1T
M]*`5KB_-ZC\J`T#YO4?E0&@?-ZC\J`T#YO4?E0&@?-ZC\J`T$&<GD=?2@-!?
MF]1^5`:!\WJ/RH#0/F]1^5`:!\WJ/RH#0/F]1^5`:!\WJ/RH#0/F]1^5`:"-
MG'4=1VH!6%^;U'Y4!H'S>H_*@-`^;U'Y4!H'S>H_*@-`^;U'Y4!H'S>H_*@-
M!%SCJ.I[4`["_-ZC\J`T#YO4?E0&@?-ZC\J`T#YO4?E0&@?-ZC\J`T#YO4?E
M0&@?-ZC\J`T#YO4?E0&@M`@H`*`"@`H`*`"@",?Z]O\`='\S0!)0`4`%`!0`
M4`,/4GOD"D4+CYCSVIBZ"?\`++\*!]?F/H)&C[Q^E`^@Z@04`%`"#JWUH&Q&
MZ#ZB@$&/FX_$T!T$7J/<'-(;'TR0H`*`"@!&Z?B*!H6@0T`9X^E`[B8&#@8!
MXI#%'!('2F)CJ!!0`B]/Q-`V(?O+]:`0F,-T`X/2@?0"/E;_`#VI!U0$8/3D
MGK0`I&6`/2F)"K]T?2@'N+0(*`"@`H`*`"@`H`*`"@",?Z]O]T?S-`$E`!0`
M4`%`!0`F!G-`7#OF@!&X0CVH&MQU`A.^:`%H`*`"@!!U;ZT#8=:!!@9S_6@=
MP``H%<6@`H`*`"@!&Z?B*!H6@0@4#U_.@=PVC&.U`7`#%`A:`"@!%Z?B:!L*
M!``!0%PP.?>@`QSF@`(!H"XM`!0`4`%`!0`4`%`!0`4`%`$>,S,#S\H_K0%Q
M^U?0?E0.[#:OH/RH"[#:OH/RH"[#:OH/RH"[#:OH/RH"[&C:1]T4AN_<.,`[
M1TS0&H$+L)`'3TH!-W';5]!^5,5V-P,X*CF@=QVU?0?E0*[#:OH/RH"[#:OH
M/RH"[$"C)X'7TH"[`A1_"/RH!7$P,_<&*0_F`"DXVB@-1VU?0?E3%=AM7T'Y
M4!=AM7T'Y4!=AM7T'Y4!=B,HQT'4=J`38NU?0?E0%V-P#G"CK2'KW#C`.P9]
M*`^8H52,X'Y4Q78NU?0?E0%V&U?0?E0%V(JC'0=3VH!MB'`_A!QS2&KBX7=C
M:/RIBU$4*?X12&[H,+NQM&/6@-1VU?0?E3%=AM7T'Y4!=AM7T'Y4!=AM7T'Y
M4!=BT""@`H`*`"@`H`*`(Q_KV_W1_,T`24`%`!0`4`(1D8H`1<GDC%`V)_"H
M.??BD/J*WW#]*8EN.H$-."X('/KB@?0=0(*`"@!!U;ZT#8-T_$4`A`?F[_E0
M'0%!STZ<4`QU`@H`*`"@!&Z?B*!H6@0TY&[ZT#`\`$`\<4`*!@`4"8M`!0`B
M]/Q-`V(PR.!R:`0I^\/I0'0:N><CH,4#8I!SC'4YS0(=0(*`"@`H`*`"@`H`
M*`"@`H`*`(_^6S8_NC^M`#_F]!^=`]`^;T'YT!H'S>@_.@-`^;T'YT!H'S>@
M_.@-`^;T'YT!H'S>@_.@-!&SM/`Z>M`*UQ?F]!^=`:!\WH/SH#0/F]!^=`:!
M\WH/SH#0/F]!^=`:"#.3P.OK0&@OS>@_.@-`^;T'YT!H'S>@_.@-`^;T'YT!
MH'S>@_.@-`^;T'YT!H'S>@_.@-!&SCH.H[T`K"_-Z#\Z`T#YO0?G0&@?-Z#\
MZ`T#YO0?G0&@?-Z#\Z`T#YO0?G0&@BYQT'4]Z`=A?F]!^=`:!\WH/SH#0/F]
M!^=`:!\WH/SH#0/F]!^=`:!\WH/SH#0/F]!^=`:!\WH/SH#06@04`%`!0`4`
M%`!0!&/]>W^Z/YF@"2@`H`*`"@`H`:OUSQ0-B<X[GKT-(8K<H3[4Q+<=0(:/
MO'F@?0=0(*`"@!!U;ZT#8C=N>]`(/XOYT!T!>H]QF@&.H$%`!0`4`(W3\10-
M"T"&X^;@GI0,3H#@GTZTACAU(IB8M`@H`1>GXF@;$/4<T`"GU!YYH!H1?3)Y
M%(;%7J?2F)@.H/J<4`.H$%`!0`4`%`!0`4`%`!0`4`1C_7M_NC^9H`DH`*`"
M@`H`*`$`Q0-NX8XQDB@+B-PA'M0"W'4"$QSF@!:`"@`H`0=6^M`V!&:!`!@Y
MR:!W`#!H"XM`@H`*`"@!&Z?B*!H6@0@&.YH'<3;QC)QTH"XH&*!"T`%`"+T_
M$T#88Z>U`A`N.YH'<`N.Y]*`N*!@8R:`N&.<T!<6@04`%`!0`4`%`!0`4`%`
M!0!'UF;_`'1_6@+C]H]_SH'<-H]_SH"X;1[_`)T!<-H]_P`Z`N&T>_YT!<;Q
MSUX]Z!ZB\>_YF@6HA`*$\]/6D/J.VCW_`#IBN(`"2.>/>@!=H]_SH"X;1[_G
M0%PVCW_.@+B!1D]>OK0%P(`]?SH`.,XY_,T!J`P21S^=`"[1[_G0%PVCW_.@
M+AM'O^=`7#:/?\Z`N(RC'?J.]`)B[1[_`)T!<;Q[_G0/4.,9^;Z9-(-1<#U/
MYTQ7%VCW_.@+AM'O^=`7$51COU/>@&Q#@>OYF@>HN!G&&_/_`.O0(,#..?SH
M"X8&<<_G0`$`>OYF@`P/4_G0%Q=H]_SH"X;1[_G0%Q:!!0`4`%`!0`4`%`$8
M_P!>W^Z/YF@"2@`H`*`"@`H`8O\`#]/\*"GU]1PZF@0W_EE^%`^OS'T$B?Q'
MZ"@?06@04`%`"#JWUH&P;I^(H!`?O"@.@U?X?I_A0-CZ"0H`*`"@!&Z?B*!H
M6@0@ZM]:!L:O\/TS0-CE^Z/I0)[BT""@!%Z?B:!L&Z4`AK<$$=SS0-:COXC]
>!0+H-/#C'?K0/H._B'T-`N@+]T?2@'N+0(*``/_9
`

#End
