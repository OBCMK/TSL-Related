#Version 8
#BeginDescription
/// Version 2.9   31.03.2010   AL
///  Vorgabe Versenkungstiefe auf 10 mm geä.
Version 2.8    30.07.2009   th@hsbCAD.de
bug fix Übersetzung
Version 2.7    15.02.2008   AL
   - Wandtyp "F" hinzu
Version 2.6    04.12.2005   th@hsbCAD.de
   - Drempelwände erhalten immer eine Gewindehülse
Version 2.5    24.11.2005   th@hsbCAD.de
   - Auswahl auf Wandelemente begrenzt
Version 2.4    11.11.2004   AL
   - GH-Bohrung von 25 auf 26 mm geä.
Version 2.3    28.10.2004   AL
   - GH werden bei allen Wänden < 1560 eingebaut!
Version 2.2    27.09.2004   AL
   - Sacklochtiefe von 10 auf 27 mm geä.
Version 2.1    16.09.2004   th@hsb-systems.de
   - kompatibel mit 11.2004.5.3
Version 2.0    09.09.2004   th@hsb-systems.de
   - bugFix
Version 1.9    09.09.2004   th@hsb-systems.de
   - bugFix
Version 1.8    09.09.2004   th@hsb-systems.de
   - bugFix
Version 1.7    09.09.2004   th@hsb-systems.de
   - an schrägen Bauteilen wird immer eine Gewindehülse eingebaut. Sollte dies nicht gewünscht sein,
     können die Eigenschaften des Transporthakens geändert werden
   - Name Satelliten-TSL geändert nun 'LUX-Trasnporthaken'
Version 1.6    09.09.2004   th@hsb-systems.de
   - Übersetzung aktualisiert
Version 1.5    06.09.2004   AL
   - Abstände geä.
Version 1.4    01.09.2004   th@hsb-systems.de
   - bugFix
Version 1.3    12.08.2004   th@hsb-systems.de
   Elementabhängigkeit ergänzt, Mehrfacheinfügung wird verhindert
Version 1.2    30.06.2004   th@hsb-systems.de
   Mehrfachelementwahl möglich
Version 1.1    30.06.2004   th@hsb-systems.de
   Automatische Auswahl Gewindehülse / Langloch
Version 1.0    30.06.2004   th@hsb-systems.de

fügt in Abhängigkeit der gewählten Wand Transporthaken ein
(dieses TSL benötigt das TSL "Transporthaken")






















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 8
#KeyWords 
#BeginContents
U(1,"mm");

double dArLengthIWNT[] = {U(1560), U(2300), U(5000), U(8000), U(14000)};
double dArLengthIWTR[] = {U(1560), U(2300), U(5000), U(8000), U(14000)};
double dArLengthAW[] = {U(1560), U(2300), U(5000), U(10000), U(14000)};
double dArLengthGlobal[0];

String sDistIWNT[] = { "0", "1000", "2000", "2000;2000", "1000;2000;1000"};
String sDistIWTR[] = { "0", "1000",  "2000", "2000;2000", "1000;2000;1000"};
String sDistAW[] = { "0", "1000", "2000", "1000;2000;1000", "1000;1000;1000;1000"};
String sArDistGlobal[0];


PropDouble dDeltaZ (1, 0, T("Z-Offset"));
String sArType [] = { T("Gewindehülse"), T("Langloch"), T("Free") };
PropString sType(0,sArType, T("Type"));
String sArNY [] = { T("No"), T("Yes") };
PropString sAuto(1,sArNY , T("AutoSize"),1);
PropString sShowHook(2,sArNY , T("Show Hook"),1);

PropDouble dDM0 (0, U(26), T("Diameter") + "  " + T("(AutoSize = No)"));
PropDouble dDMLong (2, U(70), T("Langloch") + "  " + T("(AutoSize = No)"));
PropDouble dDMSink (3, U(63), T("Diameter Sinkhole") +  T("(GH = Yes)"));
PropDouble dDepthSink (4, U(10), T("Depth Sinkhole") +  T("(GH = Yes)"));


	
	if (_bOnInsert){
		int bDone = FALSE;
		String sMsgTxt;
		sMsgTxt = T("select elements") + "," + T("<ENTER> to continue");
		while (!bDone) {
   			PrEntity ssE(sMsgTxt,ElementWallSF());
    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++)
					_Element.append( (Element)ents[i]);
    		}
    		else // no proper selection
    			break; // out of infinite while
		}

		Element el[0]; 
		CoordSys cs[0];
		Point3d p0[0];
		Vector3d vx[0],vy[0],vz[0];

		for (int i=0; i<_Element.length(); i++) {
			el.append(_Element[i]);
			cs.append(el[i].coordSys());
			p0.append(cs[i].ptOrg());
			vx.append(cs[i].vecX());
			vy.append(cs[i].vecY());
			vz.append(cs[i].vecZ());
		}	
		reportMessage("\n" + el.length() + " " + "elements appended");
		if (el.length() ==1) {
		// assign global array dependent from elementcode
			String sWallCode = el[0].code();
			if (sWallCode == "A" || sWallCode == "B" || sWallCode == "C"  || sWallCode == "D" || sWallCode == "E"|| sWallCode == "F"){
				sType.set(sArType[0]);
			}
			else if (sWallCode == "I" || sWallCode == "K"){
				sType.set(sArType[1]);
			}
			else if (sWallCode == "J" || sWallCode == "L"){
				Point3d pOl[] = el[0].plOutlineWall().vertexPoints(TRUE);
				sType.set(sArType[1]);
				pOl = Line(p0[0], el[0].coordSys().vecX()).orderPoints(pOl);
			// Gewindehülse for short element
				if (Vector3d(pOl[0] - pOl[pOl.length()-1]).length() < U(1000))
					sType.set(sArType[0]);
				else
					sType.set(sArType[1]);
			}
			
			// set type to GH if element height is smaller than 2m
			Point3d ptEnv[] = el[0].plEnvelope().vertexPoints(TRUE);
			ptEnv= Line(p0[0], el[0].coordSys().vecY()).orderPoints(ptEnv);
			if (ptEnv.length() > 1)
				if(el[0].coordSys().vecY().dotProduct(ptEnv[ptEnv.length()-1] - ptEnv[0])<= U(2000))
					sType.set(sArType[0]);
				
			
			
		} // end one element	

	
		showDialog();
	}// end _bOnInsert


// declare standards
	Element el[0]; 
	CoordSys cs[0];
	Point3d p0[0];
	Vector3d vx[0],vy[0],vz[0];

	for (int i=0; i<_Element.length(); i++) {
		//ElementWallSF elWallSF = (ElementWallSF) _Element[i];
		//if (elWallSF.bIsValid()) { 
			el.append(_Element[i]);
			cs.append(el[el.length()-1].coordSys());
			p0.append(cs[el.length()-1].ptOrg());
			vx.append(cs[el.length()-1].vecX());
			vy.append(cs[el.length()-1].vecY());
			vz.append(cs[el.length()-1].vecZ());
		//}	
	}
	if (el.length() <=0) return;


// loop over all elements
	//reportMessage("\n" + scriptName() + ": " + el.length() + " " + T("elements found"));
	for (int e=0; e < el.length(); e++) {
	// check attached tsl's
		int nHasTSL = FALSE;
		TslInst tslList[] = el[e].tslInstAttached();
		for (int i = 0; i < tslList.length(); i++) {
			String sTSLName = tslList[i].scriptName();
			sTSLName.makeUpper();
			if (sTSLName == "LUX-TRANSPORTHAKEN")
				nHasTSL = TRUE;
		}
		if (!nHasTSL){	
			// get midpoint of element	and relocate to center of zone 0
				Point3d pOl[] = el[e].plOutlineWall().vertexPoints(TRUE);
				Point3d pMid;
				pMid.setToAverage(pOl);
				//pMid = pMid - vz[e].dotProduct(pMid - (p0[e] - 0.5 * el[e].zone(0).dH() * vz[e]) ) * vz[e];
				pMid.vis(5);
	
	
			// get max elementlength
				pOl = Line(p0[e], vx[e]).orderPoints(pOl);
				//reportNotice("\n Element:" + el[e].number() + " hat " + pOl.length());
				double dElemLength = Vector3d(pOl[0] - pOl[pOl.length()-1]).length();
	

			// assign global array dependent from elementcode
				String sWallCode = el[e].code();
				if (sWallCode == "A" || sWallCode == "B" || sWallCode == "C"  || sWallCode == "D"  || sWallCode == "E" || sWallCode == "F"){
					dArLengthGlobal = dArLengthAW;
					sArDistGlobal = sDistAW;
					if (sAuto == sArNY [1]) sType.set(sArType[0]);
				}
				else if (sWallCode == "I" || sWallCode == "K"){
					dArLengthGlobal = dArLengthIWTR;
					sArDistGlobal = sDistIWTR;
					if (sAuto == sArNY [1]) sType.set(sArType[0]);
				}
				else if (sWallCode == "J" || sWallCode == "L"){
					dArLengthGlobal = dArLengthIWNT;
					sArDistGlobal = sDistIWNT;
			
					if (sAuto == sArNY [1])
					// Gewindehülse for short element
						if (Vector3d(pOl[0] - pOl[pOl.length()-1]).length() < U(1560))
							sType.set(sArType[0]);
						else
							sType.set(sArType[1]);
				}
				else
					return;

				// set type to GH if element height is smaller than 2m
				Point3d ptEnv[] = el[e].plEnvelope().vertexPoints(TRUE);
				ptEnv= Line(p0[0], el[e].coordSys().vecY()).orderPoints(ptEnv);
				if (ptEnv.length() > 1)
					if(el[e].coordSys().vecY().dotProduct(ptEnv[ptEnv.length()-1] - ptEnv[0])<= U(2000))
						sType.set(sArType[0]);

			// find index <f> of length for the distribution
				int f = 0;
				for(int i = 0; i < dArLengthGlobal.length(); i++){
					double dGG = dArLengthGlobal[i];
					if (dArLengthGlobal[i] > dElemLength){
						f = i;
						break;
					}
				}	
	
	
			// separate string array of index into double array
				int nNum;
				double dDist[0];
				double dTotalDist;
				String sDistGlobal = sArDistGlobal[f];
	
				//increase amount if distribution distance > 0
				if (sDistGlobal.find(";",0) <= 0 && sDistGlobal.atof() > 0) nNum++;
	
				//loop over the string and delete first found entry
				while (sDistGlobal.find(";",0) > 0 || sDistGlobal.length() > 0)
				 {
					if (sDistGlobal.find(";",0) <= 0){
						dDist.append(sDistGlobal.atof());
						dTotalDist = dTotalDist + dDist[dDist.length()-1];
						nNum++;
						sDistGlobal= "";
					}
					else{
						dDist.append(sDistGlobal.left(sDistGlobal.find(";",0)).atof());
						dTotalDist = dTotalDist + dDist[dDist.length()-1];
						nNum++;
						sDistGlobal.delete(0,sDistGlobal.find(";",0)+1);
					}
				}
	
			//set distribution points
				Point3d pX[0];
				if (nNum == 1)
					pX.append(pMid);
				else{
					pX.append(pMid - vx[e] * 0.5 * dTotalDist);
					for (int i = 0; i < dDist.length(); i++)
						pX.append(pX[pX.length()-1] + vx[e] * dDist[i]);
					}
	
	
	
	
	
			//collect top beams
				Beam bm[0], bmTop[0];
				bm = el[e].beam();
				for (int i = 0; i < bm.length(); i++)
					if(bm[i].name("hsbId") == "4" ||
					   bm[i].name("hsbId") == "5" ||
					   bm[i].name("hsbId") == "3") bmTop.append(bm[i]);
	
	
			// continue only if top beams found
				if (bmTop.length() > 0) {

				// declare tsl props
					String strScriptName = "LUX-Transporthaken"; // name of the script
					Vector3d vecUcsX = vx[0];
					Vector3d vecUcsY = vy[0];
					Beam lstBeams[0];
					Element lstElements[0];
					Point3d lstPoints[0];
	
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];
	
			   	lstElements.append(el[e]);
	
					lstPropDouble.append(dDM0); //PropDouble dDM0 (0, U(25), T("Diameter") + "  " + T("(AutoSize = No)"));
					lstPropDouble.append(dDeltaZ);//PropDouble dDeltaZ (1, 0, T("Z-Offset"));
					lstPropDouble.append(dDMLong);//PropDouble dDMLong (2, U(25), T("Langloch") + "  " + T("(AutoSize = No)"));
					lstPropDouble.append(dDMSink);//
					lstPropDouble.append(dDepthSink);//
	
					lstPropString.append(sType);
					lstPropString.append(sAuto);//PropString sAuto(1,sArNY , T("AutoSize"),1);
					lstPropString.append(sShowHook);//PropString sShowHook(2,sArNY , T("Show Hook"));
	
	
				// find intersection of distribution points with top beam
					Point3d pXX[0];
					for (int i = 0; i < pX.length(); i++) {
						Body bdX(pX[i], vy[e], vx[e], vz[e], U(10000), U(10), U(1000), 0,0,0);//el[e].zone(0).dH()
						bdX.vis(11);
						for (int j = 0; j < bmTop.length(); j++)
							if (bdX.hasIntersection(bmTop[j].envelopeBody())){

								// force GH on sloped beams
								if ( bmTop[j].name("hsbId") == "3" || bmTop[j].name("hsbId") == "5")
									lstPropString[0] = sArType[0];
								else
									lstPropString[0] = sType;
	
								Line lnY(pX[i], vy[e]);
								Plane pnTop(bmTop[j].ptCen(), bmTop[j].vecD(vy[e]));
								pXX.append(lnY.intersect(pnTop, 0.5 * bmTop[j].dD(vy[e])));
								pXX[pXX.length()-1].vis(i);
	
								//reset and set tsl-lists
								lstBeams.setLength(0);
								lstBeams.append(bmTop[j]);
	
								lstPoints.setLength(0);
								lstPoints.append(pXX[pXX.length()-1]);
	
								TslInst tslHook;
								if (_bOnInsert)
									tslHook.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements,lstPoints,
									lstPropInt, lstPropDouble,lstPropString ); // create new instance
									
	
							}			
						pX[i].vis(i);
	
					}
					reportMessage("\n" + T("Element") + " " + el[e].number() + " " + T("linked with") + " "  + sType);
				}// end if topbeams found
				else
					reportMessage("\n" + T("Element") + " " + el[e].number() + " " + T("is not calculated or does not have valueid beams"));	
			
		}//end if hasTSL
		else
			reportMessage("\n" + T("Element") + " " + el[e].number() + " " + "has already a link to the selected tsl.");
	}//end e

eraseInstance();





  	






























#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`8`!@``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP!#``("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("
M`@("`@,#`@(#`@("`P0#`P,#!`0$`@,$!`0$!`,$!`/_Q`#2```!!0$!`0$!
M`0```````````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042
M(3%!!A-180<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V
M-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2
MDY25EI>8F9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KA
MXN/DY>;GZ.GJ\?+S]/7V]_CY^O_```L(`5@!?0$!$0#_V@`(`0$``#\`_52B
MBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
MBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBK7F6J<I:NQ!7Y;BX+QX`^;Y;>.
M!MQ.,'?@#(P205B>8NH39$B*VY0D2*PXQ@RD&1U]G=JBHHHHHHHHHHHHHHHH
MHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHKS[XC^/;3P#HD=RL*ZAK^K
MW46D>%M#\Q8I-8UR[=+>R@9V(\FS6YGMQ-*,E1*JHKRR1H_SU)\+OVG]=\O6
M=9^,<&D:O!*[6NA:3OT?0X87WJ;:\MM(T^1+AD\R8))<R:HX7R\R;T!CIGQO
M\>O@XY_X3VRB\;^&5GC5M84AQ'&\B)B'6[2W26S>20A(TU2T?JJQH,@#ZD\%
M^-_#WCW1XM9\.W@GAR$NK67;'?Z=<8)-K?VP=C#*,$@@LDBC?&[H0QZZBBBB
MBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBOCO\`:2O)='^(?P'UZ_6-
MO#NC^,;2]NC+DQ6SVNK:3+=W;GA5>!/L%U&9&5=U@QSA&S]A@@@%2"I`*D$$
M$$9!!';%07=I:WMM/97MO#=VES$\%Q;7$:2P30N"KQRQ."KHRG!!!KXDUBUN
M/V=_B[HFI:82GP^\<WD6FW%FT[^59Q7%W:VT\+F1F9I-,N;R*[@E<9,$S0&3
M+2O7W$""`0001D$<@@]"".U+1111111111111111111111111111111113W8
M.[LL:PJSLRQ(7*1!B2(T,KN^U0<#>[-@<DGDLHHHHHHHKR_XM_#JS^)GA"\T
M-_*CU.U;[;HEV_`MM2BC)2*9@"1;7$;>5(,-@.DFUFB45XG\)_C)+X5,7PT^
M*4<VA:CH2I8:?K.I,506\2A;>QU>4DI$L<(06]\C-!+$4WLNU99_K:VN+>]@
MAN;.>&[MKA%DM[BVE2>">-_N/#+$S+*C#HRD@]J^4?VK=._X2W1O"'@'1X3?
M>+-=\2V;65K:L'O;/3)A-8W.I31!L0:?%-)'<23R[8U32YF+;8I,?68&T!1G
M"@`9)8\#`RS$DGW))I:****************************************P
M/$'BC0?"UI]KUS4K>PC/$,;MNN;A@54);6R9DF;<R`E5(7<"Q4<U\P>,/CEK
M>K>=8^&(9M!L3YB?;'5+G4[A`N4)EM))%TT$Y!6$O*#$VV;!59/.--\>^*]-
ME6:TUJXND=II2;F1+JYED"RN0))V6:&19%8,L?5ER_.[;J:_XNT/QW!#;^-_
M#Z7=U:Q200:SIKO::K81AP2(2X\RZ1?-#K'=R30YF#",,_'B7PZ\-P^(M0U"
MT3XD>(?A]!8BVO-.^P33EKAKJ?4;6X222VUS35LY8([2+,D<DGFF;^$1?OOM
MWX1^`/A=\,VNQH>MC4?$&K#S+S5]>O%;4KH2LOFQVMQ=`-()9H$,F9[F:5X5
M#2.L*+%]`CD9'(XY'(YY'(]0#^5%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
M%%%%%%%%?*7QT@N?^$JL)([:WN;=_#ULCIN6.Y247VK?O`SC:R;1$%0LHRLF
M00QV^&/!IA)4FXTR8L,QW#2Q;"R;D<W)(5XP_EKGS#@.C8"QA2DNF7;H3#+;
M72N"#D<`!&P_EM&##;^8&!:5@5^?&[<&2H]K>(LDOV=VA^\);:42@>8^Z19!
M*LB)(5P0C$E?-$8"DEG\Z\-Z#X@TF],^HW6G+!'97$$[6+7,OVN:2]%S;WY2
M2P"VD,"-=(;9)9,-=G]^%MUDF]$2[NK<'RGE4,TI55Y(V$Y+F.-E\P`%T.^(
M,)75B`OS=9I'CSQ)H)7[%J5Y!$"V%65UAD$DHD(\B1Q;&/+[D#L0&DVMM;:H
M]0TCX^:Q;LL6K6-M>*6VK)(OV*XE<QKM420A("@39M\F`EI'.>%8-ZSI'QD\
M):CM6Z:ZTIV*C]_&;B$%@<`/`OFGY@%RUNG++_M;?1;#6=(U10=-U.QO/]BW
MNH9)4P,_O(5??'QS\RCH?2M/L/0@$>A!`*D>Q!!!HHHHHHHHHHHHHHHHHHHH
MHHHHHHHHHHHHHHHHHKY=^.UJC:_H]QR'71MN5WF39'?S@"(C`20R7$8#9/#-
MD9"9\,,=VT9\JXBE@93\MV@NK9R%`E)CDC$S!0DV2O*A9E4D@@Y\MO+$28K.
M2)]@(.G3JK8"@R-/93`QQ`CD[64#S.A4GRW#5IXWC\Z>&5U=E22]CGL;A\9B
M5%NI2$*#S4"A9\@Y*[N"EK^TK%I%-[%Y1,FZ.XGM_/578*B-'+$Z/L$6X/OE
ME+;0Q#9),OV#3KA!);3/EG1`59;GS)$#NT9Q&+C]VRQ8=8R$RQW;BHJJVFWB
MJ5M;B.<#`PLC&9`(%(F%I<[G=@RA3M"AN3D_(T^?-`\4ACN-/",S`;HP;2Y$
M89C,1Y9.Z%R[ON90Q=L,@WLS0X@"K'%</;[MZM;NCRP(JH6DB=[=6C9]H)9&
MAD(,>\(SRD&_;:AJ5FRO:W`S#(-C13`%"KD02$`.(VS&4+)$,2#`*!`:[W1O
MB_XPTAEB.I3SP(`4BO4%RH2*0I(NZ[69Q;Q[0A*BW1<`[]LBD^MZ)\?(9PB:
MOI**V=CRV,K1A70[7_=2M-&Q#_(V;E,-%(<!2`/4M+^)'A#5%4IJD=FS%0J7
MZFW`R$!W7'S6WRR,RG;.P&PMG;S7:P7$%S&LUM-#/"WW98)$EC/`(VO&Q4\$
M=#WJ:BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBOFOX\@)=Z1+DJ3HVJC@LI;
MR+JQ95`'^L^:8?*!W'4'!\3@`.@PX#*NQD52%;:3!J3L5?*@$&$'[I(VICOG
M$\4W\^E>&Y-4L1`;NWATR6(W$8>)A-)!#,\B$#:/L^/F1U(*)@[L`<9X+\7R
M>+M3.BW5E%:74UO<7:W44LLD#&VC5_+:TF1Y(24\\`QR'Y44$#:_F]Q?>'A9
M2+&Z?9&FC)C-K/\`9LQ(TT3GR58HR;@"&D<84KDE=S19!TBY@9'MIG@+%P=T
M)23RC)EUB\HPJJ[BJC<923P0S$AY(M2U.TB`N+;SX5$2JD3+=1X9&9Y!%-M^
M42+M9\,V)6VC;]W7MM?LYF%M(VPEE8VMS%(SJBAY"5CNPS[?L\G!``5XAE<_
M-'.8=+O4!*JFP"3Y#$1&5)$+R17$A0E9$C;,;JV)E(#-S52304/%M/$&4[=L
M@:-E0)#NBV3+*C0O$T2E4!53L8D85AG2Z/J,8"^4[]U0DLY0QF!'E:"62590
MNX&4J-XX?&`$H21&(['@>.0*<,(N0Z1+Y4D$#QNUN2L**W$?4;=^U'CN([K)
M*(+LJ8\HT/.X#^XP#O,SB-78%F"R)M."22VIIOB;Q%H\B/8ZE<P.`2[VLTBD
M$$1PF:2%UDVG]^FT-(/F=0>K'T_1_CSXCL?*348TOH0VUOML4<<OS8VHLJ-;
MMG?B,,_F?.S=5`QZOHWQV\,7OE1ZE!<:9(Z#!SYBEPB%E\J9(9D.XL-H1RN`
M"<YV^I:9XI\.ZNJ-INL6-QO($:B812/GILBFV.^1SPIX(/1@3O4444444444
M444444444444444444445\V?M")F/P_CY=]AX@3>,@ILFT(@C!`)/F'KC`!]
M>/&(EV:2(`K#8D$B*N1CS;+51$%VH"0OEHH3'R@C!95R.$\=$2>!)A&<&6RL
MX\%C@J&`)S_%F5%/&`.P/4>7?"AC#\0-'@VG$UGK,#-O4E_*T*XG!#I\K])2
MPQQP<D@U].>)H@ZV;$!1'ITSY7:K>8JW\A."WRL7A5MN.2S;AA.?E#7]3U'2
MO%VM+87UY:*K&1TAGDCC+RZ=83R&548(Z,H7Y'5@1N+<\#Z=\)Z?#KOA;1]1
MNI)5O+RU\R[F@*Q+<2),T:O)"I:(E5B`RH`8DLP+8*R7OA&1U9&$5_"2=J$+
M!*JG>2BK(3&JMNVE@P*D[@IY4\Y<:'<61XCN[15W,Q"Y@3?(-Z9*2(X`1#^[
M(&.=HY%)#-?0@KYR2+E]RL7C(+.RGS$#,CJ&55*2#_EH[%6!Q5]=5=.)(GC5
M<G/SM"7<%%,KJ'B:%5A8950V8LY7S#NM)?021D2HDD&\%1G8J+(LDCK((V=+
M8>9M7/[DEI`_RLI---CIE]&%4IN?:RJR_NUP8FE4A7*X57)7$N1YI&[Y5"YD
MN@748\VVF#A@)B`ZLXW(KIM!S&[*';:J/-N*-D&0H3G/'?6H99X,E0I*NDH!
M9``0DGSM*PRK[DB`STR22*@:,C9Y`&W=L@1\QL3(RQ,5`&PLL28RN5R0HXR[
MX;B>R(>TN)XV4GYH7)&TGR_EM[1T/(C$?,6`T9!0[F8=WHOQ-\7:-Y:6NJRS
MPHVW[+,=P&TN0-KXB25E6!1OB*D?*,J0P]<T'X]S-+';Z[ID8#/M\Z!GCPA^
M4.\NP*&WL,*(%7"$-("V8_H?2M8T[6K1+S3;E9X6"[EX6:%F17\N>+)V.`V,
M@LC8)1F4;CIT444444444444444444444444445\[_M"0E](TAU)!2'6D"A2
M2?,&EXP0#R/+Q@]<]^A\.6;=ISND:C9+8H3&-J8634XE&-F[`(0[=I;$WK][
MSCQI)_Q1-LB#_6B:$*HQS#=.4PH4_,/F3`*C@=Q\WE'PUE,?C_P^VT*$GU8@
MDL<(VB7L&W:23M\R3H!DX'7((^N]?4&WMS_TX3[2,@ADDU$9!*@X92>,8P6]
M<GX_\=PBU\6W3N&VW`MV;/`PT%C9A03]PDP.!N`(.3G&,?4_PQF$W@;077`"
MI?P@`;<"VU2^MP-O;'E8[=.@Z5WM%9UQI&G7.?-M(LG:=R#RF!0%5.8BN2%8
MCG/''3BL.?PK'G=9WDT#`*%$P\[&-X`$H*N$"L`%R>ASG(*\]=>&M2A(;[.M
MP$`S+:.@E`!4L%C/ER-T_O,6P5("J-^.Z36L@6X\R*1BRB.6-H9L$8DCDF`B
M>5756Q\\I.T]B=MN*_FC8?OF5V5>)D,;E'4`L#'M+,-SNIFBEZE@2[$F[#JV
M$\J2$?<`RD*2@1I@IGRT98]OE\&2!%5T0@@,/+<T6B7Y*^6BJQDR]NZ`!BP9
MAMC+A6&\(%EA55P$`^1%%*;PVGEM)9W=OA07/FG,8\M?)!28>?#&@52H(B8[
M5()4HN_.O-(U*(-YEL^P1':Z.LC*5S',4:-V\K=$'`D,B\L/[A98[6V7?Y$L
M4T`=8S&ZE0PC*,H\M)'3:2NP;U9"1(N,X7;Z'X3\4:SX=NX6LKECB3;);J\8
M8!29'AE@F$9N%XW2!MXW*P&&PY^J_"/CK2O%-O$(Y$MK]@J_97;:+AQD,;0O
M@N1C)B;#@'@.H+GN***************************\-^.B#^P+"4Y`CEO5
MSE5`+01N%+,>K&+`7D-T]`?G>U7987=O@?NM5T^(-CG8+AF521MS&59FR3_&
M-O7YO,_$3/\`\(G#N3<]NFL3!>KAX!<7(W%0O8@[=QS@$`;@*\@\!N5\6Z&[
M!FEC>96(5AACIMW&XC+*`RY)`(VYPO0[5/V1K$@>TM.IW:;?LO*9(6:[4'<,
M[_F9"54E1@$?>&WY#^*Y>#Q#`47;^XL&*L)%)A^UK!#E=O#LZN<[2<JWN*^F
MOA,-G@/1XL%3%<:RI4D';NUS490N0>=HD`R<9QGO7H]%%%%,DCCE4I+&DB'&
M4D574XZ95@1Q6+/X<TJ;I`T&6+,+>1HT8GS#\T1RG!D<_='8=``,*X\)W"H1
M;744N`Q59%:`@X50L:CS84.-S!O*`W!.,+D8=SI-_:$M<6<C(IP)?+><)&NZ
M,9FLM\B+L&[)6(#*@A<54CN)8\A)IX7ZRXQ<E7=%)::6VD26-@VTE9BQ#$#&
MY]K:%OJDZDNGSJJ@J(/WX,I9"9&QLN&VC:,ONR!@R<\R27,%[DLVV;,PR@61
MSC]X)""D<N',K+L92/+^7;F/*+$RR(N`K2[-DJR^4=RJ0R29E@<B98OW3,8=
MC&)6SY@C+@U>ZT]XKJRN0L@E;@RC9(]OY8V-O(D$JX<%7+2)Y19'"L6KZ-\!
M?%J'44BT_7F\N=?E2\/W@JKM#3JO,D6Y<>:%W@MF0%")3[JCI(BR1.KQL`R.
MC!D92,AE92001W%.HHHHHHHHHHHHHHHHHHHHHHHHKQ;XZ#;X3LY`#QK$,60V
MT#S+2\;:>#P?*[#^'&><'YIL"39W,S$_-?VKO]T`^7-9HNU5QE_F8YYZ'D=_
M.]<YT2:#*JV==C;:>BM8@G*?*/\`57(`(7[Q;/85XMX*#Q>,?#6\+Y<^I6<#
MJP`42W]S*K(N`05Q&,CY0$/)P>?L.^D\S3+-PY.+*Y7&Y@65A?/LVD`G:S[L
ML3D(<$L"#\I?%N$OKEL^YOGL-'3:QV%7;6[]68LI4QN.<A67:'7DYR/H_P"$
M$ID\$V8.!Y5[?IM`"A0TYF`VKPN?-SP!G=GOD^GT444444453N=.L;P@W5I;
MSLN0KO$ID7*E#MDQN7Y21P17/WOA2SE1FM7ECF`78)I&GC)5MP#RR;K@*1A2
M4FR!R`6`QPL\5U:SO;7`E28=1*(YPTB[T01^8%.XN"JL;H+)N$:?,`LM:2XG
M:,9,30JCC_7!(X714#JHOMN5`6*/"S2$,ZA@6$AI06?B43Q.-SE+@2(KN%C$
M8WMD.Y!0^9&'7_4MGYALU%*!HS$&C\M6=W08(9$)9A(9#\OR2)&4>1F9,R*L
M6/)]B\"_$N^T.6+3KYA=V;2+%]GD8QNKNR[_`"$SFVN=[D%=K1.^3@\LOT[I
M.L:?K5HMYIMRD\)VAE!`EA8J&"2QYRAP>#RK8)5F`S6G1111111111111111
M16??75Y:;7M],GU.(I)OCL[FSCO%E5"\06+49[6W:!@C(7-VKK))"/+,;22P
M4QXCT=#LN[HZ7)O\I4UFWN-'\Z42O"T=G+J44,6HE94PQLY)U`E@<GR[F!IM
MRCICD+E@BY(7+MG8@)QEV(P%')/`YHHKQSXXKGP2OW04UBS==W'S+;7V`,=R
M,J!_M8[U\RP'R-.U"/;SYCM&2,`B.^T^$NFT!3AGX(P`5XZ<<!JJ%Y;JU3<K
M.VM`8!^1?LFG%"L:E3E6B50>``W!R01X'X9N`OC/PT[?,8_$NA,@.2&#:NB>
M86;"B06[ALL<#S7'&XU]@S/C357"X6&0IG+*O_'TQVL1EFQ-*`QW8\P_=W`G
MYJ^)\8DUG3%7.!IM@7525PT>NSR*&92#AD!3N,.=W8'WCX*R;_!SH-V(=8O(
MUW`#"FWLI1@+V/F9_$\GJ?7***********S]0TNSU&+RKF/=@,%92590P4./
M[K9"@8=6'`R#BO.=4TF[TV1@^)X"K;;@0N`R1QQX#)$7>-T89##<V!L&]5"K
M238I(DBD$*[G=(6*2ICSBC2QQ%$GAW$.9<2Y^0_Q,PW(+-%A'V*4RCA?WAB8
M%E.T,K!!&9`5D?S4"@+&N(F/(81#*?+EC,4C1[49BR*D:LUU'%<+N!A3R0N)
M%0IM`V82,@]'X<\4ZQX7O$DAEFC$;`%54%1$NU&C-N23/:8CG/.\LJ%RJEBU
M?5/A+QQI?B:".-72UU$X'V5GPEQE=X>U9L$DJ1^Z;Y_F4KO5LCMJ********
M**********PAX;TF``:?`^C%%Q'_`&+-+I4(D1+:.">:QLW2TOI84L[9$%W;
MW"".+R65H'>-_CG]K;X0?&SXDZ?X4MO`-Q>ZUH7AJXNM9OT'EVFIG7F)_L^Y
M>;2[:"';9VD,OV4""*16N;IS+*=@A\!\#_M-_'_X)S1:#\:/"/B#Q=X<M7$#
M:GJ5M+!XGT^%"0[IKC1&+6@N)7V:H3.Y4)]LB1-J_H;\,?C3\./B[8_:O!/B
M&WO;N&(2WV@W>++Q#I@'#_;M)F;S1$K_`"_:(?.MV((29\5!\:D!\$2$](]4
MT]L#`)R98\`D@`_/WXKY@B'F6]WR&`TV:X"HSX5+B^TV14*JI)81%20IQEBS
M$[LUQ&Q_^$G,38`\C4F.?E7FQ@9>1C;N;RNK@=`>N&^<?#LR1ZYH-R@P4UC3
M"A+`+)MU.WP#D9),,*C)(ZYR`#M^OKR539V9#C!5D8J-P.5G0L`2F<DGEB6!
M4%B>!7@7Q-@QJVA7"\%M/8KD9RR7MXK#",Q7[WWB%W"-1R<`>N_`N;S/"5\O
M/R:Y*02Q;(;3-+'?&/F5C@*HY&!UKVFBBBBBBBBBBBF211S(T4J*\;<,C@,I
MP00"IX(R!P:\_P!9\/369-Y8[YHD^9HPW^D(V0[,I6-0P_=XRS]6RP9FWQX$
M$\EL0T<@3:68<$0F0_ZPY/S12%!AE!VG"LRG*2C95X;H8V&*X`^571(T4R^7
M'$&8B4,\D"-M4><).2K'";1G:`B.XA>2$LSQLF%GMV+7#L86$8'VA-RGRFD8
M[@-C8?*S6UQJ&C.LMJ^^$-N2>%L(6'ED@\$6<JRQL6!"']VX0@`,?HOP3\5(
M+P0V&NR_,S%(-1VD':JH/](7:IEC5F0&55+C<3(K??KVY'21$DC97C=0\;H0
MR.AZ,C*2&4XZ@XIU0W-S;V5O/=W<\-I:6D,MS=75S*D%O;6\"-+-//-*RI##
M'$K.[NP554DD`5\X7?[67P=M[V&UL=0U_7+1V:-]8TCP[?OI$,B[B%6YOQ:-
M>!@N5EM([B(@AO,"\CTSP5\7/`/CX"/P]KL)OMS*=)U!'T[5`5/!BM;H+]J4
MH4;=;M,%$@#E7#*OI-%%%%%%%%%%%%%%5[FTM;V(P7EM;W<!.3#<PQSQ$@$`
MF.567."1T[GUK)M/"OABPNH[ZQ\.:#97L+,T5Y::/I]M=1,ZLCM'<0VZR(S(
M[J2&&0Q!X)KDOBX@;P+JA(SY4^G.!U.3?V\1VCO)MD.T'^+;7RQ`K06-S*ZQ
MV]K+IT*13S2Q10F0VUA&2\DLB+$I:W<[F8*NU@S#*D\BJC_A+]B(?ELIUY0E
MDE$5C&ZLQ0EBA4Y."<[L8Z+\IZ?,UMK-B@C"B"[BDB+M\Q^SII<Q"E3^[`FD
M*_.<AHOE!+$U]?7HD1%M]S-]GF,*D@[F+75RK'"DX+.KCG=@2`#D%I/'OBO#
MMO/#$SG`6TOXW5R%*3">$Q':3@LPGEZC'S+NY8Y])^![%-%UBVR/W.HV\F.0
M<S6,(W$'G!$2J,_W.@Z#VZBBBBBBBBBBBBBN6U?P\EP)+BQ58[@X+0_<BDVC
MG8!@)(W&<\$C/!))X0-<V,VQ4EBDBD^>)WVLC'!<!A'@MM[8\MRHW`#&=RWO
M(KE`A3"KY<,J-$Y*)"[3K')$F-R*T"H(F5BGF?ZQ]S`GE/:@O`$EM65VEA/F
MO$UNZLI8.I7<HS]X`31<$%E4,R!60?:;$9W#]Y:R^89-T9C12B!8QY<)623S
M4(\HQ[<X(SZGX'^)=WHH6VN':[TP2;I;>>4&6UBS$CRB7A8FW,B^:$\M\C?&
MK`N/IS2M7L-9M5N]/G65,[)(R-D]O(.L<\3<QMCD'E6'*L<&OG7XYZ_<:AXR
M^%GPEC<+I?CC7X6\41"X>U>\T2V,]Q]@::/YEAN(]-U",(K*TD_V50PP4E]M
MMOA]X%L[`Z7!X.\,KI[$-):2:)IT\4SJ8R)+@3V[FXE!BB.^4NW[I.?E&/&?
MB#^SAX7UN&YU3P5%'X5\2(1<016TCPZ)=SQD,B26R*QTQ_E41R6?EI&1N,+D
MDB+X+?%76[W6+WX9?$+_`$?QAHZ2QV%S<LB76II8`+<V5V59DN]1CA_TA+F,
MXN8(Y)279#+/]-4444444444444445P/Q0B,W@/Q%&,Y^SVK<`DCR]0M).@!
M.`%YP#QFOCZ;6+*SM[.TO],OKNQB73KR6Y@M(+JWMW@;S=TT8G-R`D%I-,S"
M`QA(OF<!\-Y-XF\4)=:S<+H-_MUO0-0MQ?Z=&TN^XDO;6WE$$HV*LUE=P,)%
MQ\[2NT9`>&3'@=Q*J3R87RI%D<20_*QA4R6[,-R-@KY<2';&6!\H%EPHK[.U
M!@WVL?PB^RN2<*1/<R!D;(W,RE6(_>##*=^-J)Y!\8!G_A&&PI0OJ(9MN=H!
M\/R<."RJ?-=N0Y&0H).UJZ7X9:A<>&M/N/M<'GKJ3VLZQ"18YK.."T5%>Y^0
M[0XRJJP#`1I]XMA?9K3Q3HUV=OVAK:0;"8KJ,Q.@?[I<J66,<,,LP^X_9#C>
MBEBF7?#)'*F<!XG5UR,<;E)&<$5)11111111111165J>D6VI)\X,5P@_<W48
M`EC(!`R?XE&3P>1DX(S7G&H:;<Z?.5G#1N0!!<H2T%Q'&I!B8D@`LH"D?*1D
M;%Y50^RU,%VBN9!'+&ZM*C,JI,5D=E*["#G*)(LD6\\L&,AQ&+TD2H%GB9HG
M5=QEQN:-XXEMRDOV=<LGG+,3<J"K'.]'8@!@8,\9WFWN(WW>2H4*B&7S,QK$
M&`58Y`ZA3*K+&B@.$S75>&?%FJ>'KR%K>5X)(V1/*WL=R@E6C$4KA9;15VQ?
M9F!!P6A;Y-E9GQSU<ZZ?A]\3="BA76_`^KV]W=P@M)&Z0W<-WIDT<B'<;5+D
M744L19)%>[5<L%9C]C^#?%VD^./#NG>)-&D!MKZ)3-;%U:XTV\"*USIMXJL?
M*NH'8*0?O*4D7*2*S=17QA^T]8'PMXB^&_Q/T>V/]JV/B72[2]6`#S=0:TU#
M3Y].A,>T^87MQ?6\C%23&8T.54*?L^BBBBBBBBBBBBBBBN,^(:,_@KQ&J#+K
MI[.HX'S1R1R*?FXX*@\\<5\>Z?\`ZN6?:%$5M&@(^9U$>BZI,7SUCP>`,CAC
MURM?%_Q5TWQ79?%W2M:\%;H+^?PY8S2WH,:69^RO/IUU#?%LI-$UJEFCQE69
MMPVKN3<*UW9ZE`GFWL5O!>.9KB5;&2::R8M*9"EK+/'$Z@.ZDHZ#G8ARF#)]
M;NS'SGYVM+'O.>C,XPK8*C<H+#(&,DX^\`<_5M`MO$/]@RW=PJKIYU28)(9"
MD\CO"%WL`Z[81:[MK`ABH0Y&Y7?/I-W'_#)A=S*K()XX3F3?,/OH'1HE"H`B
MA!)R-V3FR1RJ`&W*"[DL6W83))9F8DPHB%?E2X0D(Y`')!'--;8EBGFMBJ(T
M<T$WDR&1%)D,2NVPV[+LDVK</TY&6<-TEKXIUFU81F6*Y0L0L=VN)4/R_N]P
M8--S,@W"5AO"*N$<F/H+;QS:\K?6<UKC!5E>-@1D*V]93&(RI/0._!0C_6**
MZ.UU[2+S8(;Z%6?[D<Q-N[X!)\I9POG``9+1[UQ@YP03KT4444444445#<6\
M%U$T%Q&LL3##(PR/8@]58=B,$=J\ZUWPP\8,D7FR6Z#,4T+$7=NS.I<2?*<P
M8WG*#;F1LH`JFN8M]3OM-9(;L-/"9&:)X<C:QCQNMUW.878/\ZN6SLZNJ[*Z
M-1;WMM'):E'3.Y"H\E!GNA>8BS,@+'RY28W+_NP)%*1P2+)&HBN!(86=5,K*
MT4T2DF7$D;KGS&5@XR65@2,N40PM?78-!@NKO5_LT]@8)6NK:\B\VUOX98&B
M:VDCDR][<3%I%5T_>/*J;7D8*PXSX6:Y\1M-O]<\0_#/3)GL[:X87?AJ68:A
M;W5N_FW<.EBTEN4N=8O+&V-LDLUD?M*^=E6VM,$]W@_:_L[+;:>(_AWXDM]2
M@,T5_#I4]I/Y4T499`EOJ;63Q;W"@K*X$8<'>^Y=^_I%AXF_:`U;P]XA\;>$
M;OP'X*\&ZO%K.DZ!>W,D^K^)-6M+RUO=.GOYOLT$46G1/96DDL=NLT3$S6HG
MN5FD>V^K:***************Y?QL,^$/$G7Y=&OY,`9)\NW>3:!D<D+@?6OC
M33#OA@MCN(:T<F3:20YL-8B4[3M554G/(8'<..<UYGKFD1:@RRRL8YK72L[]
MB2E_*O)8YHG5F#_QQC=G:HB&5+8%?.>J+/:ZOJNBF621-*W65DS+@260DO4@
M.\,<S*JK!([,2WD*6Y<%_JVPS+;P'AA/;:=<;-[89;AK*=06P"K!)3DL`>N`
M>-Q<3QVEMIKRR2J5N;V.+9<1VTQ9Y()U6W$V8Y'#`]%W8#8^;D3P7HXBCU0K
M*-RO%>(UJQ98U3<TV\^:0FQEV1D)DLA!'S:+3SL2+NRCG`YW1D.4#2;P(DBD
M2=0=DBY)7("$X);SJ#VFGR,6#>0S$']Y&RR2$@K$P5UC:.+R?-8,TLO[ME!)
MW$&G+H5P%(M'CGVJRMY+I,D2)DJ,(`A.<ML/F;ED=!@.15%XKB'?YL+*0SE5
M3S"0LA3<\481D<E@V)74*W)R%G;9`PB0R;]D6U][8)MB-C)N)GB;8X5=@4E8
MSM`#."C[;EM?7VG[6L[RYM(U5=\?^MMT5@FT1PPH828X%\I"Z-CR8A@JP$W4
M6?C'48Q_I-O!>(O\=ON0X!51^\A\P,^Q3)M$`R90`0%)'0VGB_29R$E,MI)\
MWRR*)%VJ6!<-`798_E^](D?)`ZD"NAM[NUNT#VMQ#.A`.Z&1)!@@$9VDXX(Z
M^M6*********Y/6O#45['(UJJJS`@V[?+&<B09@88\D[I'8H/D8G.%8!QYX1
M=Z7<,Y<Q%97)-P)%A#JH+17@"!X2F7"S+U!7<=TGG/M07D-XHMI(A'<+&O\`
MHS`&5L?9U5&4E$OH'`5U=FR!\H"A%#<QXN\(P^*+*S$4X@O+"\FO]+G,3Z@J
MW1BFM'E:R>2#[5;K'</RAAG1HE(DV;R^]X9L?^$5TK2K6PO)[B/2D3?<N(X[
MB:Z5VD:]G**$BF>[FGE'E$QM(I*%)""/J+P1\3Q<1V]AKLJ1S*%C^V.HC620
M"-76>+*O"=\NU6*J`T3>8.&=_<(I4F19(F#(P!4@@C!`(Y''0CI]1P:DHHHH
MHHHHHHHHHHHKGO%L7F^%/$T0&2_A_6448S\S:=<!<#CD'&.E?%&DRH\5A)'O
M_>6\0Y`W.&.I_(&=ST7(7:@8`+D'DKR=_&69]C%HYK:_@8(QCRSZF[1@"3)P
MZ*=IR-N[#$#[WS)XQM)8O$.JSQ`-<6FJ7$[`*X>2(1&6XLT"D?/*)0VSH91&
M&Z5],Z3*CZ/H<J.)A)X;T"1)0V6`?2-/D24,`?F92&!R/O$D]SQOQ'7?X:L.
M-H3Q#%$#AR-UU8S@#:%/0P+R-Q.XXQM.9/V=[.UUSXA^'O#NL+)?:/>:9J2/
MISW%S%"OV/0S=02((7C:/$EO'@HRD^4N2P&3]LZG\`]%92=`UK4](<;BL%VL
M6J6(RK+L6!_):-2&;G>Y'`'RKL/F6K?!OQSI6]K6"VUJWP%+:1?+!<+$?.9C
M)8ZGY0F=<("D+DL)!MR2RKYOJ5EJFC3"'4M.FTV50X6+5+.31B?+5=CB4;(#
M+C:-T<LA/RD`!T+5H]9D4JMTDT3,6_UYBE@)&6C:!)%\H,LC*`L3Y_=%0@*Y
M-IY=/8#[1;K"REV1HUEB8DJZ(R!]\?EE`/NO]XG^!G)JMHUE+^]M+A%,4AP\
MK23I"Q8K\TT&YIEW"0$F.,.KRMQYC52.EW:MA%6ZVX($<D,L[HDD>WS);=2R
M>220`=Y;!8L&&Y:;;@5\Q0'`#Q"2'[2#(,JS`Q@2J8V2']X2%Q(`!R!&T'R6
M$D;3J4^56M76=P%B&Y(W0"<!)(Y%.W+_`.DELJ&/E[5KXDURT)6*[6]VE5,4
MX5@&C"Q21J9_*E4F4J=V]U`D&%(9#+TEOXW"MLOK!TQMS+;G"8>39&1',0<L
MN3C<2",=P3T=MXBTBYVA;R.%V&0EQ^X(P"2-S?)D;6!PQY4ULJRN`R,K*<X9
M2&!P<'!''!!'X4ZBBBBBLK4M(M=2C99%"2[2JS*,D95E`D7($J@,V`WW<Y4@
M\UYC-:):336<BRSBPDV'R&9[O3'($\;64OEAI+=LH^&3"Y=0@X%74,L*?,RW
M=K.J#[3$(B&,8<0HZ`LL99"JK*`0"N%"+&(I+,JO"3<PD.`H,K"55!4[0WEH
MC@,@G,N[]WM)(\V/(5:;%<%&VPDPW*G>\>[*S7'F+\D9\W:92Q+*64%&0(2Z
M]/3_``9\4;K0S':ZCYMW9)N78K@RP!D56^R,7!*L[OB)2>"2K+N4#ZET;5+;
M6M,L]5M"&MKV-IH"!@&/S9$0XWL0=J@D$Y!)!Z5IT44444444444445DZ\GF
M:'K,?]_2=13_`+ZLYE[?6OAW084SI<:?NO+LH]B'(0""Z>`!ECDRK&20#Y]H
M('+`-7&WMPZ0J=H^:^PN6P7D9HIW4LOW,@*>%Z9X(RM>`>,[<_\`"3:M^\D4
M>;"3M)54WV,/]W)Q^^5L@G)*$8&!7OF@L/\`A'O#\BH%W:'I2A5`V#&FV#%=
MZX&X;V)&WY2>IW`#E?B(&3PHFQ,;=9LIACG`M8I&50F2.2YQ\H[8ZY,O[.,W
MV?XP>$8^/];JL)(W94/X<OK=1@C[B&=U^7(^3Y:_5*BHIH(+F)H+B&*>%\!X
M9HTEB?:P9=T;@JV&4$9'4`]J\[U;X2^!=4$FW1ETJ5PP,VBRMIV`ZR!L6T6;
M7[TA;FW.2H!RN0?,=5^`-Q$';P_X@0Y/RVVHP_8<H"`D<ESIT,MOM52X^73%
M)!P>Q3S'5_AKXVT9GEN-!N)XXVWI=Z5'%=G"A,N3IC/.I0*,R316X`5L#"Y;
MCQ-/;.8S'()(W"&.:6.38R$`1R_:!,597\QGQ.OSYR21N$ZZI`RCSU;;^[58
MYXRT2@(C%2MTTWE,%7&^(\G=GS!E*K&TTRZ3"&*$B10OD-+;R,SDA@5Q=G)`
MD5MFW"SK^\WL!'4FTN[19-DB7*QB(@R^5<M`$BE*RN(9&V2G:@?<ZLIW[6S@
M+1:&>`J#'<6ZJ(UV[VDA5HWW$%;G[[%S-%)A_EQ&VU"(S#!'YA9$5(V947!B
M#6S11LLT;&6WG5EQYBK($48!`SG8AN+,%_<VA0V]W+:,4!"RE[(GRF0+O.QD
M5-DC(Y``9D'EX!..EM_%.LV@19DCNXU)3>Z'>!A!&5\MMTI5LJSR%>C,>HQT
M%IXTT^;BYAEM-O#."LL2'>T>V20!<-YBE0%#YZYP03TEMJ5A=A3;74,FXD*H
M;:Y*[0<1OAN"RCIW'K5VBBBO)-<=AJ]\J?*6O9%^8J679IBH'7+'(4W<)"D,
M!YH)4%2%KIJ"61#2R11QO>&V\AG1(FNF><[8B4(CE(@*X)8,4"X)8;=*)P/F
M@D"[]T2IN,2,QCWK\Z_-;3B78NTN,J"H?RC\SKB#SBYC1(G78%C2(I&9'DF)
M*!`N/]%A7&(OWGRX52X!J*5FW+.'CGSY<,C9!D;<H/G(KG;DG&\#YB9"=Y(8
M?7'P)OAJ/PB\"WJMN$VCXSTYBO+J%AC<<8:,C&>,8P,8'K5%%%%%%%%%%%%%
M%5;Y#)97D8.TO:W"`GH"T+J#^&:^$]%DVO9_>.V`KM`(`+:YIT&<AAT,@'H>
M0>F#PVKIB7;DEH?$+88,R@$61"!]IR%954+M(`VGL"1XAXYBQXKU%<C:RZ2_
M3?LWV,`X*X#$M&W')0Q@'G@^T>&95F\*Z#("RJ-/M`BG)12+:VBVAMF-QV8`
MW?*(<;1D5B?$5V;PA*^0Q6\22/!/+L;5!_LDOP,CYCG).<&L7X#W`A^,/@J.
M-OE.LO"JCDD3Z>L+/@Q\DA@``V><$@@!/UKHHHHHK)U/0M%UE-FK:5I^H!5V
MJUW:0SR1@;L>5*Z%X2-[X*,I&]L=37F6K_!+PG?;Y--DOM'G.2HCF:^M2[!0
M7EBO6:>0@+D*+E%!/0CY:\IUSX!>((%+Z3=V.HK",HL4SZ7=SN`C'-O-NM(U
M)AQ\\\I+3G.`6:O)-3\$^,O#Q+W]AJ<"0[4+36TD<#M'A6*W-NLL$R%HQRB\
M;U^<ATK,.J7R?+.\3D"16:]26)1M21XF@NHQ,FY!)*RM*P9<.,9V@6O)^T`>
M9I)8!FE\RTGAN(9@0T`EW+F-%$1&05<;<8V\!7-IL14^5-<6TC.VZ&:!V@7R
MMH=2DN&$3'M#&F2NYB!B2JC:7<PD-`DC`Q[E-E(Z2N5*1QGR!M1D=LC(0(51
MO^62N!2?>,^;L)(8!)8Q!,59),>3-$RGYFC,9+!`1`<[=A9F@(F799;0`%5=
M&WVORN`,R6Y1RK(4&&*@I&-_S1@)K6FKZO9@_9KXR"//[G/F'"IN8"W=,0;`
M,X"S/L'`)4;^BMO&EU$T<5Y9QNS,X!B?RF^1B&VJV6D"X'*Q#(93T!:NAM/%
M.EW.`S2VS`E6$R9"N-N%)B+%<ALC>%X&6"Y&=Z&X@G&8)HI@`"3%(D@`)8`G
M83@$HP^JGT->6^)5>/5+\(=O^E6LR,P)"-/!IT3C.TML+J@(!V_.0&4D[?,/
M'3NNB7FV,JL?B!)=C;2QW&>0._3`#7!4("2%'T"UO`.N:A?75QH]PPN8+32X
M[V*X<O+*(C/##):3A`5,48D)5BJNBQD`X";?31=/:_,`+B)=T+(S!Y+<HSC<
M'7/G1J%*%47(S(."X<6SY-S")H&+*T2JDB$;V*J'2"56D9HRVU?W4I.?)5HF
MRJ1GZ)_90N&N?V>_AK(\@D9=-U6WW#IBT\1ZS:*OW$^ZL(7[O\/!/4_0]%%%
M%%%%%%%%%%%-90RLAR`RE3C@@$8./>O@724V3QEBI#&.W52V%22+7[1F102&
MPJC>`W7*Y)+@5RVNN(]5FAX7;JXNI#C:RJVEW;*69B`Q`#-\P!X4L,YSX1\0
M49/%-RQV*5ATT87((<6\<:*%S_KA*ZY4C(;<>P(]C\(C?X*\/XP1Y5]R2%,2
MP:Q>JD?RJ!S%&/EP">&Z`U2\?1X\&7;,-K13QRA695SNETWRR0WW5*N3N&.V
M3C@\%\$9`/BEX'N]P;=XHT2(`;0"MW%8HK@'#!5+A1U!^4Y)(`_8.BBBBBBB
MBBN0U?P%X0UM6^W:#8>:R[1<6L0LKA2%VQOYMKL,C)QM\S>!@#!'%>7:I\`M
M)+3S>'M:O-)ED+/Y4\4=S&9&7:2983"_0+AI5G(V\[NWGNJ?"SQYI/\`J[*#
M6((R"MQI5Q#YJ,8T7*VES$CA5WE%6"VSB`G*A@3YM?QZA8S-;7=G)8W)`#V^
MIV#6-WL!="?WB;F0R?(6/D_*HQR-M9IU8PDBYLW$:DMFVF:6W<YDW/)%,+A7
M^5`5;`P&R2"%`8MUH<[KMD^Q.WS,1#-:EV*(TBH;0W-L&6,?,S`G(+D@A,*=
M+\Y-UJ;6]*K%L,$D:W!<LKF3=;DNJM,R'Y45MQ+%06*K3EM;NT#J6F5`54K=
MPK=1@%5N%#38+PDQJQ*G:P*[<@-AZK&0A`]J[1-L3=:.EP`$<LKF&X*NA#`J
M<;?OG.T*NQ;>[8-NM[Q4D50H1GDMIUD=@K%WE8;Y`?E1895SN,?&8V%]9;B[
M5Y;J1Y)/M.DQ#SCO:0+J-K)@/*[Y1H(#@ECDJ.=Y8CC?'2#_`(16Z?+E$U-)
M,@`,LC7.GP1)AB#M^:1F*GV92-YKD_AG)%_PDUQMV_O_``[?S9!+H7$EJR%F
MD3[ZJD.P!FX`.2`,^T1X\JVB&`%6_P!P'E$L8+J_._S@,N&>!S@@Y+C&2N6S
M(Q/;;+G3P!Y\4(>V*(R2J1YL8:,!H^K#,>W&_##:Z<_2O['TN_\`9[\#QX*M
M;7GC2W=2Q9@R>.O$K@-DDJP5U!5B2""#GJ?IFBBBBBBBBBBBBBBBOA:UA\NX
MGS@F#6]911P-BVQDN$BXY&Z=5<@;@0O8J*X3Q#$5\27@Z;EMRD9!3"B">(,F
M<+]ZXC`P,_NR22`,>'_$B(+XJD<X42);%LJHRHN[.(`$#*@B.0[@<G8^<!`:
M]1\"EY?"&CH`S>7'?%0$;>?,U:[9MX(&Q00``1NR57DY-3^.U\SPA>JW"XLR
M<,Y#?9)-'EC#*6Y(V+\Q))))QP!7E'P>E2U\>^!F)&$\;^&'+;L`0P7MI$!N
M<[P0%)8[>1D'AAN_9,@@XQ@CC!X(([8HHHHHHHHHHHHJM=V=G?0-;7UK;7EL
MWW[>[@BN(&X*_-%,K*>"1R.A/K7G>K?"'P/JA9TTZ;29V;<9](N&MB,,&VI;
M3+-;1K]X82!<;SC!P1Y+K/[/-VA:;0M:MKA@"?(O(I=.E(53\BSVQGCF=VP/
MGCA7[H8X7->=:CX$\:Z`2-4\.3W=K#D?:;>.*\B2`2.H<WEFDBHK1\[9HT8'
M:K99P7QTO;;_`%1DDMS'O!CN#MV8#>:G62(#>K#;*N!M48P&`'@M9>61'+*[
M1RM"C.5##>(IK?:H02$D?N7(<E@K%!FO+HUO=86.>VE8\?99'@FV99D(9K@0
MD`N5!VH2!AN<,*H&R;3REIM2(K=6]R6@1VA$<45T&E7S27;F1,A_,_U9&<J&
M/%>.$SX5U`9V+&UG,N1C;F\T\`/D]!Y*GMP2/<</\/)XK?Q1;RR2QK_Q+M<N
M&W*%B6&RTN]N65_*).P)9QOQT`&&^;)][T>PUG6+S3C8>&O$$UC'+*[WTNDW
M-MIP26>29/+NKEHXB(UE1V0%F53+E,(Q6IH=O'93W5KJ0"W$8FTRYM95$<D-
M_:M"DUGLW9BGC\O)&<[H]_W2"/=?V/U:'X-QVC(T7V'QKX\MEC<GS$4^)K^X
M4.I`V'$^<#(P0P)#9/U'1111111111111117P_=)]FU75T`9=NO^(U50I#E8
M%E#*,DC`+X&<?,=I8'!7AM>7_BL(H^"98HRBL2H,J7;>7'GC"N$8')]%.-^1
MX=\480OB*W==I\RP$^>6#^5>WL:E0P`0LD;!3N7!BY'S`/Z1\/&7_A%-/A#L
M<-J2LH9Q]V^EE&YOFY,.Y26RH&"0H)-3^,5EE\(7QR2\<.&ST&R:R^;[V&*H
MR+\I!PJKC"*3X?\`#FX-OXM\.3[618?&6DS8;._"ZC$\:L$&!A<C!&><D,,B
MOVKHHHHHHHHHHHHHHHHK"U7PQX>UO/\`:VC:=>NV!Y\UM']I``50%ND"S(-J
M(/E<<(HZ`5YCJGP-\,7)>32+[4]$E8DJBRK?6BX\PIF*XQ<-M<P_\O0^6W`^
M\Q>O-]7^#'B^T5OLO]D^(H%?<J+(+.\(#)_RRNA%#&0"Q!6X=L1Y^\0#X[XA
ML;WPI]L&HV$VDSPZ=?7?D:IYB*(3%,BR+*[(&LU*R(&4A,B1<D(0/C;7/C1X
MTUM=6\+Q>#89YQ,NERMIIU.^E$]A=11N8ML;[_,:VVG@9$KD?>XU_AQK7Q.T
MSQQH-U8>$-.L]5BCO4M5UZ[FM(%MI=+OX[A[A%#W&!`URRXB8^9M`!SBOT\T
M'X@V5UIEI/J%U:PZS%`T5]80/-:6;7%L);86U@NJ74RS6QC86ZGSEEFCD\]H
M(&00U\C:MJNES_''5Y='OK*ZL;N"?63%;W-G<R6&L/8/I6HV%W-``Q87%G%*
MBS1@0B_(4CYL_3O[(\C?\(%XUM&R3IGQ?^(.GY.02(;RSD3@D_=295X9Q\G!
MQ@#ZGJ<Q02(J0:AI]M<EU4)K<L^EV;[@<"+4(+:\A$FX!0D_V?.[()`-7I_"
MOC6"U^TC2-&G"JS2"U\1-+$BK)MRDTFD1&153YF8QIM*N,$*&/"^%/$MOXIT
MMM2MX&@6.\N+)T+F6,R6^P^9!*T41E@=)$96:.,\D%00172T44444444445\
M2>(U^S^(?$"*-WD>(?%(.TN0&^SWLP+(-HVB24(O`ZGYAG#<1XA3/BR(!B52
M&W`R7)4K//(JY4':N^%DP<###KN`;Q#XM#R]8T\Y+;;4#"[L_+J>IQ`8#;3S
M,K?*#D`KD[OE[CX=2@^$FVY)MM8U>U"_*^T"#2+@;0H.Y"DSDY4<-SU`.]XK
M18_"FM2#:PAT^[G16+>7Y<0L[E4/'/WY!EL-C:>#MKYR\+ETUS39XG*B#6M(
MN5+%AO*K"4)QG/WE^]\P96'5J_;@XSQP.P/)`[<X'\A11111111111111115
M6[N);6%I8;&ZOW7=BVM'LDF;:CL-K7]W;0C+*$&Z4?-(N<*&9<W?XCG;"6^C
MZ7%OWK--/>:S</")UVV\MC#%IT5G=/:D[Y4OKV.&5"BK<HPE5O\`8]W<`?VC
MKFISHRH;BSL##HUD9D6V.ZUFL8QJMK`MQ;O*L1U64L+F6*9YX2$7YI^,^C65
MCXET^6VA;S)?#J12RSW,]Q=W9_M2^MR+B^NI'N+EQ9ZC>6RM+,Y2WN&A3;"#
M&_C'B35/[&\":IIF@6VGZ/+IVEWRSZW86Y@UZ_G6WO;R6YN=29A);OO1T`LD
MM5$>U7\PEC7@_P`/B6\8Z#<RR.LAN+B'>OS-B?394>0*P"M(9)N5(!4@L5&[
MCVK5I/L]I#E%;9=2*RL6(*'R48,%Y^8R$Y.XJ!M`(XJO=D?VM;(=H=M92)&/
M+I'>Z3+<8!C+`C<5P"2-K<;0<I]!_LE_)H/Q@AW;A!\>/&[*2<GR[K3?#EPC
M,>F6D,_0GA03UKZNI"H8%6`96!5E(!!!&""#P01QBLVZAUJWTW4+#P[K=QH\
M=_8WED]FZB[TO9=VTULS16DAS92JLS%&MV6-'^=H9#D&IX7T0^'-#L=(-P;N
M6"-OM-VR#?<3NA0-N?<XCA7RHXE+?+':PH<HI4]"2A8<&-206V_/M&Y]P1&(
M.-C1XW.2#$P)/F`Q-P`,[E4``MYC)'L!$7WRS;1AI2K$,P7R9&)\L!V3ID8*
ME25*D%65E)5E92`58$$$$`@@@\BBBBBBBBBBOB;Q@OE^,/%BX))U76&9`O(6
MXAAC#`L#@M&<#'.$+`=:Y76/+7Q,DSJS)]CM91D9)&V]E8`<#*KL'!8?=S\W
M(\$^+4>-0T]Y68!4N@GWRKO%J,JE2^UBY\U(B206_>`>N>E^',OE^%;J+/S)
MJ]Y*H8L-X.GZ-$"2&_>%FM@V,(`48Y8MA.U\0R(OAG6^R+IMVO1'5%-@LI5L
M,.=\#$[EQN0X&2Q7Y?TJXD\X3+@>5<PH`&(PL=PJH&4_\M,(,9^Z#D#=C'[A
MJ055E^ZRJRGIE6`92/8J01]:6BBBBBBBBBBBBBBBBBBOF;X[1A=<\+3$A5:T
MND8Y*\6]Q'*1)A3^[`D/3G&_E1DU\T>*%,FB>)86/(TK6UA*G&UA;W4B<J1N
M!Y7DX^?TKP[P`ZKXI\)2AMC-JUE:;BK`B6]W(I<,PWD,$&W@':<')!D]^U>/
M;:*/+Q*&N8F"$/AHX%9P0#E`"H0`KZ$=:S)75KG2)]V`+W0[B1652PC$$EK*
MQ4L0R-Y$NW<&(;N=N4]Y_9.81O\`&VU#LQ3XJW%XVX)N!OO#VC8RT?RDD0`X
M'0$<`$`?7M%%%%%%%%%%%%%%%?&'CN-XO'/B),F-9-2R2,L'69-("%0VU5=7
MF<D[6QT^:N'U=&DUBPEC(VMIP``Y!WV[^62!N)7]\N64@9!]"%\-^,H)DL'2
M1T+Q:EM*D*RE=0ADC`.&&=XQR#]X\_=*;?PP_P"0)<P]1'K14(!G,8@LPNUF
M?*`^7URO)!8@[17=ZNGG>&M:CRV!!<!B2H(5[&XA!R>0!T&0``>^./E.R7[.
MU]@KQ?V!R0P.V2X5@^-RMLQ(@QM&2R@\`D_N!I,OG:5IDW/[[3[*7G)8>9;1
M/AB?XANP?<5?HHHHHHHHHHHHHHHHHHKYP^/,.;[PG*SB.%K+Q-"Y/<FWL`G`
MY./,(`]9!@CG/S9XF\O^S]2CQR='UB1T`W_N_M%Y"0,`?PRH%V[CP-N,?)\Z
M^!)F/B'P=.H")%XDT1W0$EB\NL0QD*%<8VK&I;:,8SCI7T_=)Y\T*.-H%S.K
M;=TD9"V4<(VG`Y5Q&S$`@[?[N<\?*_E6MA(O#VJV(=B<W,8M]6G:>)MN/NQW
M6>-N/M&TC`*I[O\`LL2*OBGX[VB841^)?!=ZJ`,#&NH>#K9U0L<`X\D]%'7C
MY2N/L:BBBBBBBBBBBBBBBOD#Q_&!X\\1@';NU'1@5)V];+1F^501DN+ELDE0
M-Z?,`Y->=RL6N=(DR60:="=I0`9^S1E@'8$DAD<$$$!0A.XL<>'_`!91F.E,
M<D*U]$FT[6C)O75F0A,@;?F/S8^]D8;Y;GPHG;^R]<RY9K;5-))R/,"BYL;H
M%<X`RK6C#`(&5)&,`UZ;<(6T748E8JTT<<8^5BH$AEB7G@`[ER>2,*IZH0/D
MBVB'VB[C15,8ELW7!PV((;T,Q.`7"M!`N<?P$'&:_;'PG,;CPKX9G.<S>']%
ME.1AOGTVV;YN!\W//O704444444444444444445\\_'U2(/"L@)7-SJMJ\@8
M*(X;B.P9]P+#*LT$:D=><="<_-^IJEQ%<Q@AA)9W46Y>?DN-2G1&!8\9RC$$
MGCKU#5\L^#I6CU/0'C*^5%KNFLVYAM>)[Z!8#MW'D2R[^N57')[_`%;<JOG6
MT>&7R]1NHN6'RA$@R(W0X090#"GT7)4+GD-5^6UEC*@PI/?*X*L%F:/4M-DA
M`9`9`C([`E6Q^]&W)R![=^S#-N^)O[041RI=/A#?(K'<3'/X6UBVR9"<N0UC
M@G`R<D\MEOM"BBBBBBBBBBBBBBBODGXDQ*/B!JN6VM+/H)"@+N(%II(7`?KM
M^SS'<`0!NR6V[4\VC`,5F<Y$5LT"D`@D1R&-,JP!R1$,G(QR=O.!XI\5@YL[
M1^K-<ZA""01O#3W0;(4%06E56&X*0J!OEQAH_A-'BU\3QEMNV;PZQ.TG.(?$
MCDKM)R<,WWBOW"23DFO6;AREEY7`Q/IXVH<GRV7S1@@C'SJ6?WVJ=V,'Y.AB
M\F2XWD%A'`K;=H+M"UW&00ZCRS^]X8,VTRC"DYV_LM\/9/-\`^!Y<[B_A#PT
MY/7);1K(G/OG-=A1111111111111111117@_QV3_`$#PH^/D77]K-P`/W'G*
M#[%H!D'((!!%?+=V`(QL4L%MX(RJ^6,AXTNPJ$.#N>2,@]2",D@$A?EGPX[6
M]SIK8`6WU.WGDZ@D6US9;3AL/`P(1^2#^[<\`#'UWJQ9;R-&'W]2F9\94+,9
M_L\@5AR"JIM.'//S\`K7%:RO[BZV,VU;D1[N4\T/8B>,B-B1N\ZV!39M.4'*
M[C7KO[-+F'XP_&.(-F._\)_#"_3`W!A;P:_;(?,``?"2X&..3@#JWV_11111
M11111111117S#\1(HQX^EWL!YTGASATW1CR[:]8EL`Y4>5&Y'7]UR1\N?--1
MCM;,W]U)<VMM:KM2R@6&."WMY9;6[EB=I%)\PBX63<@*1$&-1%O0&3YB\:ZT
M^JZ4D=U'';7UOK1218"X29+Z*[N1/%YI&UE(="H+$$H3\S&-+/PNG98-=V`*
M&CTF=57G:8TU$1<-V(;H%`RK=<U[!*,QQ<@!9;<X7:%`2TFB"%<9PI#'G&"J
ML!@\?+EX7CFO!MV!;B8,%^?Y4NIQ&JD#<QV[3TW''`P,5^P'PHF\_P"&G@5\
MYV^%]'BXYQY%G%!CJ>GEXQ[=!T'H%%%%%%%%%%%%%%%%%%%>&?'N+=X7TF7&
M?(UV+.#C"R6%]$2`#EB"RG`!/&>@-?*UQ)F8QQ$J5N!9&)V"D_9H8@6+$*#\
MRL>F,HV3D$CY1A+6\U]%$#F.Y"+*A``2-4A9E"G,05DB.<_*`=V!D#[(UY8E
MO6=1ATUU?F^Z@AGN)V>7<S'<")(TWG[PC55`!('&:GF*/47`#*EM'=F1MY:0
MQ1:A`790F&"J2<X##YN1C!]#_9NF9?C7XSB?<KWOPL\+790H1_QYZ]J%G\Q)
M.&7S`H"\$`DY(R?O*BBBBBBBBBBBBBBBOF+XKQ(?&@5PK*VC64A5LX!D36K8
M8!5@QS&O``P#DD@5X:VB6=PUNRO-`6:X%U]D<0+<.M[*H.%W,%%O%'&%!4[5
M"X&"#XYX]T^RL]&:XMX6+RZU;(C\&50L5U$(=RXV[V,3."<,1'SC`.;\*XU`
MUJW#-^ZT>TG7@A`(98+8`,Q.1BXD(`"D_)GYCAO;7C"Q(<;2L:/@@$Y<NI._
MOPH(7&0&;CAVKY=U)H_[4U`+G#:I?0N2<GRX[LP(^Y3@@)'N``)``&#@9_6?
MX)N7^%/@;."4T58"1D9:VNKFW;@@<JT17H/N\\YKU*BBBBBBBBBBBBBBBBBB
MO$_CW&9/`T2C.!K=F'P"2$:RU&,D?*0.7'+$#TRV%;Y3N&6Y?S(TR1J&IS/(
M<')2.W4')<_>C=G&TG`!!P7Y^4G5H;_6;95VE;Z]A*AL%3'=W<4DA#J0%2.V
M8;FR&P,;=V:^P-24S8GWQ@-?:-.IR2!).9]H4.,CYH4&,Y944\%CMY'4-JI*
MN56*:VGC(.TJ3'=084L%"EMUPRNV,X<`E179_L]2[?C[<1C*_:?@)!*RDL7>
M2U\>Q1S/(2XW,6GBR3&<D'##!4?H!1111111111111117S=\7!Y?B_3Y"%*2
M>'[12"2"/(U34@2"@++\ETV2%/X8Y\<"-%<O"PVE+JZA(&#C=<3!B.ASEV//
M()P1QBO%/'HSX=N^`RPZE9M\H9FR64GY1QD-*.S<!B,-C;S/PL8)K6NHY!W>
M'V\L$N,;M5T<84J,#:8F(^8=?PKW!2'500,)%*,@$#,<)("L!G<&<LPP`2#R
MP*A?E_6U,?B+6(2"HB\07\A$B@9BEF5V`&3M`E\X9/0J>V!7ZI?L_P`WVCX/
M^"I>FZSU!<#@#R];U./&,G&-N.M>QT444444444444444445Y)\:HW?P4VPE
M2FI6SDA0P"_9KQ#N]`-V<Y&"!GC(/Q^!AK>13'Y4$5_"TFXX)N;#2;N!B`!N
M.R23#%B1E<@YVK\M:B7@US6EB4[I+S4$@4GYC*-2OVB\L<$X55Y#9&W=S@X^
MM))&N(+!XU*[D\/3,2&)F6*.R:+*2;6=L7"*3A@V%8?*I+<Y=1@0S(K*'@DU
M1)$PI!#VZ2D*S#Y<M"'X*G*]"2*Z3X$2?9_C]X?*$F._^"WB*R##`R]OXQT7
M46!`ZK\YP3DY3)8EB3^A=%%%%%%%%%%%%%%%?-OQK5DUO2)!A2VD^6F0S`[-
M5B#@J.H`G4\$8&>Y%>-9)U/5`!M\O5+XHJ@<%?WJ#:N1G.T$8SQ@\UXUXV('
MAB_D;+!+F*8J`<*0T<;%!O'5V`QZG/-<M\+XU7Q+>1<MY_A^4.P)79Y>J6&T
M+M5PV2).<@8'.!DCW!1B$R*`0I8'()4\6R*&]0&RP4Y'R].M?+7BA/(\7ZWL
M!"+?7S[=I".XNKASRB_*V9&)*@8W8`^?C]1?V:Y1+\&_"@!XA?68A@$#!UJ_
MG!4G@J?.[>A_'W6BBBBBBBBBBBBBBBBBBO+OC(@;P#JK''[FXTR09`."=0MX
MOEST8B0CCDYQWKXW=U>0K$@3:K*ZA`$.W2XXI0NYQN15@B4!>I0@%BH#?,>O
MO);^(=5VA&_TN_95V%/G-U$8PH7!0CS&&[CH2>:^J].5)-"T%O+:,W/A_P`,
MW64#!XW;3=+"Q.I!5W,I0G`4?N\[6P2V`X&Z\A;:`=0<[G(.`RS6ZL<@DD^:
M$&<EO+QDAJM_!>1H/CW\.QM6+[5X#\<6;!074BT_L:YV>9@G*LJY.XJK-MR-
MQS^CU%%%%%%%%%%%%%%%?/'QI4+JV@N5SNTG4_N_?_T;4=(8;0,DX,X7:JC/
MF\G&,>$W+&/5M9D`QOCBNV+G(#MID3;<@*60E7')XVG/6O*/&4<DGA'5WB.W
M<ULR.K%Q_H][82DN.CE@SD%2<@-@'.*X;X;2D>*6*C#MI-X%5AE#Y#0W;C+?
M,9/+MY".3CD\$Y/OS*5A`W;F:!"ORX/[TVRI&!@C>!')CG.(]W!XKY8\6P`^
M,M6VM]^ZN2I3@A9$4(0"?D`8[1T"!%!^8X/Z6_LMON^$NG)@J8-7UB)@0PZ7
M"2+PP'\,B],CW[#Z)HHHHHHHHHHHHHHHHHHKSSXJA/\`A`M=+KN6/^S)-OKY
M>L:>V/8$`@X[$U\3E0HQ(KKYT3G:PRZ#[0Z*=^X9)BC63<5(_>!2,@D?-WBI
M3!XFU20`NJW;)L98UPLEO;%2H!(X=",E5&6W,!GCZ;T*4OX=\.M\Q\[PQH^5
M;)*!)[*-`-Y+<?9\98\*``,J2N`9V6[ND`C((T]T;E9(2FH-"T:Y0_*)$X;Y
MCG?\P))6U\,(Q:?'7X+<QJTEI\3=/:(,ROMA\*6DZ$(-H8+-:708DL`TGRJ<
M^8?TFHHHHHHHHHHHHHHHKP+XXQ,%\.2H2FX:G:LP!8CS+O0I4.-P`4>0X).!
M\V">0#\Y:I=&'5+\,HB631].?YLJ`[:;-^\4Y`W#:%+#N$P3P*\[\3`+X2U1
M`Y7-B)@`QX474%POW.,+L"@888R`&%>;_#3(\66FY-J2:;KHW')W,-&NY8&1
MV(RFY)\#;]U=RD#K]!70"2(JOQ]GM0REE!PT2LHV*1A3MW$'^+)).03\V>+U
M9?%.JR+N#)-;PH@*D%7M;>;>/ESE9)I%7[V.<D$@G]$OV5)4?X8W*H3B#Q7J
M\(SD]+/2I,Y)ZDR-D#OR>2<?2M%%%%%%%%%%%%%%%%%%<-\2U#>!O$*[!(&M
M85V'[IS>VP^?!!V#.6P<X!QSBOB=5DY(1-]JTUO&JXD(5"TA=`P7@3N,$;\A
MEZE?G^;O&GR>*-7;`(%U`SY!<LK:99S;OE*EI@94!.?F(8C'&?HCPQ(9_#OA
MQ=KJ5TJR:4#`0-$US*Z!4("%BCNP&`QMDY#&N>NCY=[J$)!16TVXG`S$Q^2&
MY*-')@`C>D9(/R9E9B0<"KO@_-M^T%\&;C<R(OB7XDV*(0%`CN_".O11(H\L
MG:_E(S9VC?&`-IZ_I=1111111111111117B'QJBWV6@G.T+=70Z#@YLI%8MN
M4A5:($@,N1D]5%?)'B>39J4)^4M<>'K1L`9<*EO<*`6RP<[F<Y8@\_>^4YYS
M7HV;PW?1$EF73&R!\Q/E+;,2#@E2Q4GYLL`<D8(%>6^`'\OQ5HNS(C>TU6/S
MB[.H8:=JD)!Z]4G&[&XXC)QGK]!7#A[N?[P/V:PDXCVC!C902"QV`GG@G)QG
MMCYX\<JB^)+\$<NVCLS=9,,$0XRX_P"6:J%`R,C!`R,?>W[(=P)?AQK*#^#Q
M?>2C@`E9])TA02`%_P">&>%ZL2<$C/U51111111111111111117)>/%+>#?$
MFU=S)I5U,JG)RT"><HPK`]8QT(/I7PNPD19%\R1F-^TS`L0J/.F$+-L12Q\B
M1@V00&]'&WY_\>)Y?BF]`_=;1:3LLGSHJ"QMD),;#&[RH]S;CU'0%0*]S\'3
MF3P9X<*[W672]9A=F0`Q?8]0U9<`=06\L-DGH?O')"X]Q&DNM,PR//L[JQ1E
M7*A&N)94!`QL;R8I=HP>=I.-O$6@ND7QB^"LPD5BWQ!NXEQT8ZAX5U';B,,?
MWA$Q4,.N<G.<U^G]%%%%%%%%%%%%%%%>+_&KY-'T5@S)_P`3.XBWY(5-VFW4
MNYL<@@P`@J0PP<'!.?D#Q-#B>Q,H"`Z79V^XKCRE::\@7*L#\J[T!`X'_`2!
MGZHC'1M3R6^;2KHKGGK8G."<D?O$..00>3@C(\-\!R26WBGP^61@%>>08=U;
M]YH\UNZLK95`9)X%VCD^=TR,U]#H1NDER"&LXSO4*JD12Q@-\I^9?WAX`(RX
M//5?`/'P:+Q*I`4%[73&93GK%-:CE@04(3<N&X&=Q&`<_<O['K;?!GB2WSGR
MM<M)>0P8_:-*MV)8,>"2I..HY]J^O*******************YKQHA?P?XI51
M\W_".ZT4`&<NNG7+(,8.06`&*^#9RC"3:"%4V*8!!!\JV;))``R)-RY``81!
MN=V3X)\0$*^*KW<H&Y;3&[*J"L<1!EC(.-S(Q*[E*F,C'`Q[9X#*2>"?#TFZ
M-0L7BD(&",1^^OY0Z;F.U55Y<,`%!V';EVW9$ZM;7D\YW2-'J<4&YG)P;A+_
M``"-JA]HVKG!/*_=!.W+2:.T^(WP6V1X$'Q@\$V2[@J<7^C:I;D`X&460KCD
M[BBCJ@K]4:***************\<^-B$^&M.8<[=7F4J."0WA[7B"",?=*`D=
MQD<]&^2/%05DTI^A:R@^Z=N"-39TRH`^[EAD%<DDG@8.;J:$Z7=1$`8TR^VE
M`22);*"5%!/7:)%.2P4B3@\%J^?O!T@/BOPPT>`/[<L[7<"$=1/J0M&WE>65
M3"/F7.?F4A?X?H2(D^>H.<:4"JCEB6N(MIQ[E,``?S&/"_BH@B\1::NT*C6M
MM\S'>@2*\F9PNP[5PL:L!D+NC4Y&[!^U?V/9LZ-XTMN]O>Z`<9!`\VTU#NOR
MD%8TP1@X'.<@U]D4444444444444444445C>(HQ+X?UV(C<)-&U.,J."0]E.
MI`^N<5^?SD++#)"2%E9'&TMOCQ--'$T?R[O,8A>`P'?(*[:\*^(L<*>)@54J
M9=-M)5W'/EC?JJQKG;R2L,?S'&0P&1E0WTK\$/!W@[QSX7TV+7XK^ZELI;_[
M/I;:A)8V%U;+>>8\L:6D<=SYB,4$LB76"MQ#L"?.TGKGQ:\#^#/#/PT\0W'A
MG0+?2'TN+2]9CO;:UAN[X6VA:E8R:T"US-YMP3H:ZQ,HD<9E:!@`7R_QY)J0
MN-9^"FK30J))?BW\+=0\J*0QPVYFU7RI6C8X>5%MW>,"0D[=F[IM;]8B-I(_
MNDCN.G'0@'\P*2BBBBBBBBBBBBBBO)?C.A;PA'@9VZM;CIG;YMGJ%N&)VD@!
MIADC!]3C-?(WBPL(++:`)E*#CYLL=195PKL-V/M$1`;(_>,,X#YS;I/.L[F&
M'",;9XHE`VH5?1K/"ASR&9SC&<$;<JNX$?.?A;=%XC\.21KM*>(].90W*D1Z
MC:W#;``"3L+O@=Y2#T`'T?;@;)F_OZ5$JY.UN5:1<`/B7+2<`<L"V,Y"UXA\
M5H@^MZ?+R-L`"D*3)"!=WR';DEO,)DC1N005)YVX/UE^QK,"OQ%CS]Z;PS,H
M"[0=J:XCMC)VELQG`)'7%?;]%%%%%%%%%%%%%%%%%%4-5C,NEZE$"5,EA>1A
MAC(+V\B@C/&1GO7YXSNANK%Y!\IGA3;$H"@&2(F*,2\<RS?,",98D$A\GQ3X
MH$?V]I4OS9>T6.4#"!5-S?2@$!0-BB:5\!%RS`@`?>]4^&-P9/",#Q^8I@UN
M\M%EC$D90QPVF[:0^!S.I!4$[V8C=Y?[OI=0U'Q!JC>(-,NM;U5;9;9TD03P
M2O<PO&8A$[7=M+M4"0JKH(V`)`<*`B^.:U#'I=AX!C@=S9Z7\0?AT]L)-K-#
M%:>(+&6`RL54>88Y50LY^8*IRNXY_7*BBBBBBBBBBBBBBBO,OBXF[P5=MC(@
MO=-FQT^[=(OWLC81NX8,O..0":^1=;5);.T=B-T<Q18\`DL^J6MV&'S@KB-D
M8C`(289`(^;.:(1W*Q-R%'E!@&(W?V?I\8*H`,E68#(^\58'!&*^7=$Q_:VC
ME3Y8B\1:>[*<[]L=U%#)E,\X6,]5`;('&23],PLOE6PSQ)I5J6!8%CMF7/()
M+N%P#\RX`/"XP/%?B@K+>Z42JK^YEQGC++>AD4G&=V&8\%@`2".0!]/?L=2L
ME_XOBP5\W2=&F<9P`8[N^0`+C@$L6(!(SSSG-?=M%%%%%%%%%%%%%%%%%%,D
M7?'(@Q\R,HST^92!GVYK\YW4L;%5#+Y%PLDD9=4<RM<6<9C126.=D>3G:&)<
M'@*5\8^*6%U#29&8;G65&?=@O$E\$1@BY\O*R@[<#&[)RI"5Z-\*I=WA"XB#
M1J8O%#J\:DD%9-/TZ'*KN+$!EFX5_O$=<G=U%@@&HZH\H&UELT.Y@P*S;90V
M=NU$\AU8M@8`8%<GCQ[X@R?8M`A;<T0T_P`1^&+P'YPT8M_&,%NS$J&(.&CX
M8\`D@;F(/ZZT444444444444445YW\5%SX)U+C(6[T4GH,`ZUI\><'KRX'X_
MB/CW4W0V%ML;#P7:;\,5R[1V+DAF)<%7:0XR6W[RW7*TII"MY/M*L(%)7;EB
M)3:V;[OEPI^XS`G(&X_P'(^5DD6ROI9<NWD:G$%C)V;"+V\<%OG"YWF,YRH/
ME$KP"3]0S0K%/%&0JJKPP.5P$'^F7'`/`QM@X(Z;1@CC'C?Q7"POHH+'=+%?
MOM4]!!#:R@E@OR[?M&><8)!&[`KZ!_8^F5?%'BFV7*LWAV&5PHVC"ZG;860E
MB7=6D(Q_"%Y'*D_?U%%%%%%%%%%%%%%%%%%%?G9<(T=[*N6*PZEY2\`JQCG?
MSRJDD[_D7H,@+[J:\+^+#G&D_+M4"^BB.0#+B\A<;AD#S%@V`],G.<C:!W_P
MJG1=#N(%+%8_$,08*`<L]G;2#*J<A1(@;@M_JAC<&)KMK;;#-=21$$8L'?NQ
M=(HC,2H.?E9GW9R#D`\*0?%_C,&M?!?BN2//[A]'N5QL*QI;>(+.\64,I#;"
DHP,;EQM"9/(_7E2&`92&5@"K*0001D$$<$$=Q2T444445__9
`






















#End
