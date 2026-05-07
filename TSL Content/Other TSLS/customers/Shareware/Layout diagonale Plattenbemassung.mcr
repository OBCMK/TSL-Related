#Version 7
#BeginDescription
Version 1.1   13.10.04    th@hsb-systems.de
   - erzeugt eine diagonale Linie mit Nagabe des rechteckigen Hüllmasses aller Platten der gewählten Zone.

MK: 10-8-04: 
   - Places a single diagonal line on the sheets. Use the prop dialog to show the text by setting the height and setting a colour. If the colour is set to 0, then the text will not appear.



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
Unit(1,"mm"); // script uses mm

int nPrec = 0; // precision (only used for beam length, others depend on hsb_settings)


PropString strDimStyle(0,"HSB25",T("Dim style"));
PropDouble dbTH(1,1,T("Text Heigth"));
PropInt iColor(2,3,T("Color"));
PropInt iColorDia(3,1,T("Color Diagonal"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select the viewport from which the element, and possibly active zone is taken")); // select viewport
  _Viewport.append(vp);

  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(1); // use color red
// dp.dimStyle("ISO-25"); // dimstyle was adjusted for display in paper space, sets textHeight


// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

dp.dimStyle(strDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

dp.textHeight(dbTH);
dp.color(iColor);

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

// collect the items
Sheet arSheet[0];
  arSheet = el.sheet(nZoneIndex);


for (int i=0; i<arSheet.length(); i++) {
  // loop over list items
  	Sheet sh = arSheet[i];

	if (_bOnDebug) {
		Body bd = sh.envelopeBody();
   		bd.transformBy(ms2ps);
		bd.vis();
 	}


    PLine plEnv = sh.plEnvelope();
    Point3d ptEnv[] = plEnv.vertexPoints(1);

    for (int j=0;j<ptEnv.length();j++){
    	ptEnv[j].transformBy(ms2ps);
    }

    double XMin = ptEnv[0].X();
    double YMin = ptEnv[0].Y();
    double XMax = ptEnv[0].X();
    double YMax = ptEnv[0].Y();

    Point3d ptMin;
	Point3d ptMax;

    for (int j=0;j<ptEnv.length();j++){
	if(ptEnv[j].X()<XMin){
		XMin = ptEnv[j].X();
	}    	

	if(ptEnv[j].Y()<YMin){
		YMin = ptEnv[j].Y();
	}    	

	if(ptEnv[j].X()>XMax){
		XMax = ptEnv[j].X();
	}    	

	if(ptEnv[j].Y()>YMax){
		YMax = ptEnv[j].Y();
	}    	

    }
	

    ptMin.setX(XMin);
    ptMin.setY(YMin);

    ptMax.setX(XMax);
    ptMax.setY(YMax);

	if(iColorDia>0){
		dp.color(iColorDia);
		PLine plDia(ptMin,ptMax);
		dp.draw(plDia);
	}

	if(iColor>0){

    		Point3d ptCenter=sh.ptCen();
    		ptCenter.transformBy(ms2ps);

		ptCenter.setX((XMin+XMax)/2);
		ptCenter.setY((YMin+YMax)/2);

		String strText=sh.material();
		double  dbBr=U(sh.solidWidth());
		double  dbH=U(sh.solidLength());
		strText = dbBr+"x"+dbH;
	
		dp.color(iColor);

		if(dbBr>dbH){
			dp.draw(strText,ptCenter,_XW,_YW,0,0);
		}
		else{
			dp.draw(strText,ptCenter,_YW,-_XW,0,0);

		}
	}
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`#_+_`-M/SH`/+_VT_.@`\O\`VT_.@`\O_;3\
MZ`#R_P#;3\Z`#R_]M/SH`/+_`-M/SH`/+_VT_.@`\O\`VT_.@`\O_;3\Z`#R
M_P#;3\Z`#R_]M/SH`/+_`-M/SH`/+_VT_.@`\O\`VT_.@`\O_;3\Z`#R_P#;
M3\Z`#R_]M/SH`/+_`-M/SH`/+_VT_.@`\O\`VT_.@`\O_;3\Z`#R_P#;3\Z`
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
H`'OTH`/-?^]^E`!YK_WOTH`/-?\`O?I0`>:_][]*`#S7_O?I0`#_V:4`
`

#End
