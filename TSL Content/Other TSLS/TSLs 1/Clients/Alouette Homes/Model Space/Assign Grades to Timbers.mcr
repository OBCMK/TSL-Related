#Version 7
#BeginDescription
mk:30-8-04:Dialog Box added. 
MK:10-8-04: Default TSL for changing the grade of Timbers. All based upon hsbid.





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




PropString All(1,T("Strong"),T("All Other Beams"));
PropString BP(2,T("Weak"),T("Bottom Plate"));
PropString TP(3,T("Wood"),T("Top Plate"));
PropString HDR(4,T("Wood"),T("Header"));
PropString Jack(5,T("Wood"),T("Cripple"));
PropString Sill(6,T("Wood"),T("Window Rail"));
PropString HDRC(7,T("Wood"),T("Jack Over Ope"));
PropString HDRS(8,T("Wood"),T("Frame Rail"));
PropString SILLC(9,T("Wood"),T("Jacks under Ope"));
PropString BLOCKING(10,T("Wood"),T("Blocking"));
PropString StudL(11,T("Wood"),T("Studs on Left End of Panel"));
PropString StudR(12,T("Wood"),T("Studs on Right End of Panel"));
PropString Stud(13,T("Wood"),T("Studs"));






String arHsbId[0];
String arGrade[0];







if (_bOnInsert) {



showDialog();


//  default spacing
arHsbId.append(""); arGrade.append(All);   
//
// special spacings
arHsbId.append("32"); arGrade.append(BP);//BOTTOM PLATE
arHsbId.append("4"); arGrade.append(TP);//TOP PLATE
arHsbId.append("71"); arGrade.append(HDR);//HEADER
arHsbId.append("78"); arGrade.append(HDR);//HEADER
arHsbId.append("77"); arGrade.append(HDR);//HEADER
arHsbId.append("18"); arGrade.append(StudL);//END OF PANEL SIDE 1
arHsbId.append("24"); arGrade.append(StudR);//END OF PANEL SIDE 2
arHsbId.append("114"); arGrade.append(Stud);//STUDS IN PANEL
arHsbId.append("3"); arGrade.append(TP);//TOP PLATE ANGLED WALL SIDE1
arHsbId.append("5"); arGrade.append(TP);//TOP PLATE ANGLED WALL SIDE 2
arHsbId.append("94"); arGrade.append(Sill);//SILL
arHsbId.append("83"); arGrade.append(HDRS);//HDR SILL
arHsbId.append("86"); arGrade.append(HDRS);//HDR SILL
arHsbId.append("73"); arGrade.append(Jack);//JACK
arHsbId.append("74"); arGrade.append(Jack);//JACK
arHsbId.append("79"); arGrade.append(Jack);//JACK
arHsbId.append("80"); arGrade.append(Jack);//JACK
arHsbId.append("95"); arGrade.append(SILLC);//SILL CRIPPLE
arHsbId.append("96"); arGrade.append(SILLC);//SILL CRIPPLE
arHsbId.append("99"); arGrade.append(SILLC);//SILL CRIPPLE
arHsbId.append("130"); arGrade.append(Jack);//JACK
arHsbId.append("105"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("214"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("84"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("88"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("90"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("66"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("67"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("68"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("69"); arGrade.append(HDRC);//HDR CRIPPLE
arHsbId.append("81"); arGrade.append(Stud);//KING STUD
arHsbId.append("82"); arGrade.append(Stud);//KING STUD
arHsbId.append("131"); arGrade.append(Stud);//KING STUD
arHsbId.append("133"); arGrade.append(Stud);//KING STUD
arHsbId.append("412"); arGrade.append(BLOCKING);//Blocking Up
arHsbId.append("12"); arGrade.append(BLOCKING);//BLOCKING











	PrEntity ssE("\nSelect a set of elements",Element());
  	if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
    		for (int i=0; i<ents.length(); i++) {
			 Element el = (Element)ents[i]; 
			 _Element.append(el); 
		}
	}

	for (int iElement=0;iElement<_Element.length();iElement++){
  		Element el  = _Element[iElement];
  		Beam arBeam[] = el.beam();
  		for (int i=0; i<arBeam.length(); i++) {
				String hsbid = arBeam[i].name("hsbid");
        			String strNewGrade = arGrade[arHsbId.find(hsbid,0) ];
 				arBeam[i].setGrade(strNewGrade);
		}
	}
  
  eraseInstance();
  return;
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
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"@%CQ0)NPNT=W'X9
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
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
F"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H``_]D*
`






#End
