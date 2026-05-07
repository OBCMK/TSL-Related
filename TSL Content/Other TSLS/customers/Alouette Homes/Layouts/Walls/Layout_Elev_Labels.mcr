#Version 7
#BeginDescription
Blocking Down uses hsbID=12
Blocking UP uses hsbID=412

MK:13-8-04:show the height of the blocking piece on the elevation.
10/8/04:MK - this tsl will show the plan and section studs using different symbols. This is all based upon hsbID values.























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
//
// KR 2-9-04: added drawing of Cross code along beam axis
//


int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 2;Unit(1,"inch"); // script uses inch
String arDir[]={"Horizontal","Vertical"};
PropString strDir(1,arDir,"Direction");

char cBS = '\\';
String strBS = cBS;

//String arHsbId[]={"114","18","32", "4"};
//String arCross[]={"S"     ,"S", "B", "T"};

//we could use this instead of the long strings above
String arHsbId[0];
String arCross[0];
//
//arHsbId.append("114");arCross.append("S");
//
//arHsbId.append("41143");arCross.append("FJ");

arHsbId.append("32"); arCross.append("B");//BOTTOM PLATE
arHsbId.append("4"); arCross.append("T");//TOP PLATE
arHsbId.append("71"); arCross.append("L");//HEADER ON TOP OF OPENING
arHsbId.append("78"); arCross.append("L");//HEADER
arHsbId.append("77"); arCross.append("L");//HEADER
arHsbId.append("18"); arCross.append("S");//END OF PANEL SIDE 1
arHsbId.append("24"); arCross.append("S");//END OF PANEL SIDE 2
arHsbId.append("114"); arCross.append("S");//STUDS IN PANEL
arHsbId.append("3"); arCross.append("T");//TOP PLATE ANGLED WALL SIDE1
arHsbId.append("5"); arCross.append("T");//TOP PLATE ANGLED WALL SIDE 2
arHsbId.append("94"); arCross.append("W");//SILL
arHsbId.append("83"); arCross.append("H");//HDR SILL
arHsbId.append("86"); arCross.append("H");//HDR SILL
arHsbId.append("73"); arCross.append("J");//JACK
arHsbId.append("74"); arCross.append("J");//JACK
arHsbId.append("79"); arCross.append("J");//JACK
arHsbId.append("80"); arCross.append("J");//JACK
arHsbId.append("95"); arCross.append("C");//SILL CRIPPLE
arHsbId.append("96"); arCross.append("C");//SILL CRIPPLE
arHsbId.append("99"); arCross.append("C");//SILL CRIPPLE
arHsbId.append("105"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("214"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("84"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("88"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("90"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("66"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("67"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("68"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("69"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("12"); arCross.append("G");//BLOCKING
arHsbId.append("81"); arCross.append("S");//KING STUD
arHsbId.append("82"); arCross.append("S");//KING STUD
arHsbId.append("131"); arCross.append("S");//KING STUD
arHsbId.append("133"); arCross.append("S");//KING STUD
arHsbId.append("2023"); arCross.append("N");//NOGGIN
arHsbId.append("85"); arCross.append("F");//HDR CRIPPLE
arHsbId.append("138"); arCross.append("P");//Post
arHsbId.append("130"); arCross.append("P");//Post
arHsbId.append("25"); arCross.append("S");//Post
arHsbId.append("26"); arCross.append("S");//Post









if (_bOnInsert) {
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

Display dp(7); // use color of entity for frame
dp.dimStyle("Alouettetsl-dim"); // dimstyle was adjusted for display in paper space, sets textHeight

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
	
/////////////////////////

Element el = vp.element();

CoordSys csVp = _Viewport[0].coordSys();

Beam arBeam[0];
arBeam  = el.beam();

for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bOK = false;
    Beam bm = arBeam[i];

    int iHsbId = arHsbId.find(bm.name("hsbId"));	

if (iHsbId>-1){

		double dHL = bm.dL()/2;
		double dHH = bm.dH()/2;
		double dHW = bm.dW()/2;

    	Point3d ptM = bm.ptCen();
   	Point3d pta = bm.ptCen()+bm.vecX()*dHL+bm.vecY()*dHW+bm.vecZ()*dHH;
   	Point3d ptb = bm.ptCen()-bm.vecX()*dHL-bm.vecY()*dHW-bm.vecZ()*dHH;

   	Point3d ptc = bm.ptCen()+bm.vecX()*dHL-bm.vecY()*dHW+bm.vecZ()*dHH;
   	Point3d ptd = bm.ptCen()-bm.vecX()*dHL+bm.vecY()*dHW-bm.vecZ()*dHH;
            
		pta.transformBy(csVp);
		ptb.transformBy(csVp);
		PLine L1(pta,ptb);

 		ptc.transformBy(csVp);
		ptd.transformBy(csVp);
		PLine L2(ptc,ptd);

		double dStr = dHW*.8;
		if (dHH<dHW){
			dStr = dHH*.8;
		}

		CoordSys cs = el.coordSys();

		Point3d pt0 = cs.ptOrg();
		Vector3d vec = ptM - pt0;
		double dhg = _ZW.dotProduct(vec);
		ptM.transformBy(csVp);

		PLine Plcir; 
		Plcir.createCircle(ptM,bm.vecX(),dStr);

		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
		//dp.draw(bdBeam);

		String Cross = arCross[iHsbId];
 	

			//////////////////////////////////////////////////////////////////////////////
			// KR: Here we define what to draw: text, offset, point
			Point3d ptT;
			int bDrawText = FALSE;
			String strT;
			int nOffsetX;

			if (Cross=="S") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "S-";
				nOffsetX = -5;
			}
			else if (Cross=="B") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "B-";
				nOffsetX = -5;
			}
			else if (Cross=="T") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "T-";
				nOffsetX = -5;
			}
			else if (Cross=="L") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "L-";
				nOffsetX = -5;
			}
			else if (Cross=="P") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "P-";
				nOffsetX = -5;
			}
					else if (Cross=="J") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "J-";
				nOffsetX = -7;
			}
					else if (Cross=="W") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "W-";
				nOffsetX = -5;
			}
			else if (Cross=="H") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "H-";
				nOffsetX = -5;
			}
			else if (Cross=="C") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "C-";
				nOffsetX = -5;
			}
					else if (Cross=="F") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "F-";
				nOffsetX = -5;
			}
					else if (Cross=="G") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "G-";
				nOffsetX = -5;
			}
					else if (Cross=="N") {
				ptT = ptM;
				bDrawText = TRUE;
				strT = "N-";
				nOffsetX = -5;
			}
			
		
		
		
	

			// now draw the text
			if (bDrawText) {
				Vector3d vecX = bm.vecX();
				vecX.transformBy(csVp);

vecX.normalize();
double DDOT = vecX.dotProduct(_XW);
if (DDOT < -0.05) vecX = -vecX;
else if (DDOT < 0.05) {
DDOT = vecX.dotProduct(_YW);
if (DDOT > 0) vecX = -vecX;
} 
				Vector3d vecY = _ZW.crossProduct(vecX);
				dp.draw(strT,ptT,vecX,vecY,nOffsetX,0);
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0!)N;S
M%&X]N]396^\J^HPL2`"<XIV%<2F(*`"@`H`*`'+T;Z?U%)C0#[A^H_K1U#H-
MIB"@`H`*`"@`H`<W1?I_4TD-@_7\!_*A`QM,04`%`!0`4`.3[Z_6D]AK<%Z-
M]/ZBA@AM,04`%`!0`4`%`#\D(,$CD_TI6U'T%+L%'.<KW^M*R'<CJB0H`*`"
M@`H`*`"@`H`*`"@`H`*`"@!__+1?PJ>GWCZC*H04`%`!0`4`%`#EZ-]/ZBDQ
MH!]P_4?UHZAT&TQ!0`4`%`!0`4`.;HOT_J:2&P?K^`_E0@8VF(*`"@`H`*`'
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
*`4`%`!0`4`#_V<_7
`


#End
