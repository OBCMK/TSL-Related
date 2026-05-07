#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.09.2009  -  version 1.09


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl takes care of tools which are needed when a floorrafter intersects with a wall
/// </summary>

/// <insert>
/// Inserted by "JBL-Balklaag Plaatsen"
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.09" date="01.09.2009"></version>

/// <history>
/// KR - 1.00 - 30.06.2005 - Pilot version
/// KR - 1.01 - 05.07.2005 - Added cutback of dovetail
/// AS - 1.02 - 10.07.2009 - split and beamcut applied as static tools
/// AS - 1.03 - 13.07.2009 - splitmargin added
/// AS - 1.04 - 13.07.2009 - add tools static
/// AS - 1.05 - 14.07.2009 - showDialog
/// AS - 1.06 - 15.07.2009 - tools are non-static again; tsl remains active in the drawing; Apply cut when split has been performed in a previous execution
/// AS - 1.07 - 17.08.2009 - Inserted by "JBL-Balklaag Plaatsen", use envelopeBody(TRUE, TRUE) instead of realBody
/// AS - 1.08 - 28.08.2009 - Allow multiple splitheights
/// AS - 1.09 - 01.09.2009 - Subtract cut-out at top and bottom while checking for intersection
/// </history>


U(1,"mm");

PropDouble DiepteZ(0,U(7), "Diepte Zij");
PropDouble DiepteB(1,U(7), "Diepte Boven");
PropDouble DiepteO(2,U(7), "Diepte Onder");

String arYN[]={"No","Yes"};
PropString pSplit(0,arYN, "Split or Join balk");

PropDouble dDoveCutBack(3,U(20), "Dovetail cutback");

PropDouble dSplitMargin(4, U(15), "Splits marge");

///////////////////////////////////////////////

if (_bOnInsert) {
  _Element.append(getElement());
  _Beam.append(getBeam());
  
  showDialog();
  return;
}

double dDepthDove=U(28);
double dXWidth=U(25);
double dYHeight=_Beam0.dD(_ZW)-U(20)-DiepteO;
double dAlfa=5; // angle in degrees

if (_Element.length()==0) return;
ElementLog elLog = (ElementLog) _Element[0];
if (!elLog.bIsValid()) return;

if( _bOnElementDeleted ){
	eraseInstance();
	return;
}

if(!_Beam0.bIsValid()){
	eraseInstance();
	return;	
}

// find in Map if the _Beam0 was already split
int bHasSecond = FALSE;
if (_Map.getInt("bHasSecond") && (_Beam.length()>1) ) { // the second beam is the _Beam[1]
  bHasSecond =  _Beam[1].bIsValid() && _Beam[1].vecX().isParallelTo(_X0);
}

if (pSplit==arYN[1]) { // request to split
  pSplit.set(arYN[0]); // reset value to No

  if (!bHasSecond) { // can split 
    _Beam.append(Beam()); // so at least 2 entries now
    _Beam[_Beam.length()-1] = _Beam[1]; // move number 2 to end
    _Beam[1] = _Beam0.dbSplit(_Pt0,_Pt0); // add new number 2
    bHasSecond = TRUE;
  }
  else { // must join
    // if it has been split, then the _Beam[1] is valid
    _Beam0.dbJoin(_Beam[1]);
    _Beam[1] = Beam(); // reset number 2
    bHasSecond = FALSE;
  }
}


Beam bmSecond;
if (bHasSecond && (_Beam.length()>1)) { // the second beam is the _Beam[1]
  bmSecond = _Beam[1];
}
bHasSecond = bmSecond.bIsValid();
_Map.setInt("bHasSecond",bHasSecond); // reset the contents of _Map

// add dovetail
if (bHasSecond) {
    // altijd voor zorgen dat dove in zelfde richting staat
    Vector3d vecOffset = _X0;
    if (_X0.dotProduct(_XW+_YW)<0) vecOffset =-vecOffset;
 
    double dHH = _Beam0.dD(_ZW);
    Point3d ptOrg = _Pt0+0.5*dHH*_ZW - dDoveCutBack*vecOffset;
    Vector3d vecX = _ZW.crossProduct(vecOffset);
    Dove dv(ptOrg,vecX,_ZW,vecOffset , dXWidth,dYHeight, dDepthDove, dAlfa,_kMaleEnd);
    _Beam0.addTool(dv, _kStretchOnToolChange); // male beam
    dv.setEndType(_kFemaleEnd);
    bmSecond.addTool(dv,_kStretchOnToolChange); // is added with parameter : endtool active: will remove all other endtools during action
}

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= elLog.coordSys(_Pt0);

Point3d ptMidLog = csEl.ptOrg()-elLog.dBeamWidth()/2*csEl.vecZ();
double Breedte = elLog.dBeamWidth();

Plane pl(ptMidLog,csEl.vecZ());
Beam arBmLog[0];
arBmLog=elLog.beam();


Beam arBm[0];
arBm.append(_Beam0);
if (bHasSecond) arBm.append(bmSecond);

for (int i =0; i<arBm.length() ; i=i+1) {

	Point3d ptCen = arBm[i].ptCen();
	Vector3d vecX = arBm[i].vecX();
	Vector3d vecZ = arBm[i].vecD(_ZW);
	Vector3d vecY = vecZ.crossProduct(vecX); vecY.normalize();
	double dH = arBm[i].dD(_ZW);
	double dW = (abs(vecZ.dotProduct(arBm[i].vecZ()))>0.5) ? arBm[i].dW() : arBm[i].dH();
	
	Line ln(ptCen,vecX);
	Point3d ptInter;
	if(pl.vecZ().isPerpendicularTo(ln.vecX())){
		eraseInstance();
		return;	
	}
	ptInter = ln.intersect(pl,0);	
	Point3d Pt0 = ptInter;
	_Pt0 = Pt0;
	
	Point3d pta = Pt0+vecY*dW/2;
	Point3d ptb = Pt0-vecY*dW/2;

	Point3d ptc = Pt0+vecZ*dH/2;
	Point3d ptd = Pt0-vecZ*dH/2;

	pta.visualize(1);
	ptb.visualize(1);

	ptc.visualize(2);
	ptd.visualize(2);


	BeamCut Bm1(pta, vecZ, vecX, vecY, dH*2, Breedte, DiepteZ*2);
	arBm[i].addTool(Bm1);
	BeamCut Bm2(ptb, vecZ, vecX, vecY, dH*2,Breedte,DiepteZ*2);
	arBm[i].addTool(Bm2);
	BeamCut Bm3(ptc, vecY, vecX, vecZ, dW*2,Breedte,DiepteB*2);
	arBm[i].addTool(Bm3);
	BeamCut Bm4(ptd, vecY, vecX, vecZ, dW*2,Breedte,DiepteO*2);
	arBm[i].addTool(Bm4);
	
	Point3d ptBCen = Pt0+vecZ*(DiepteO-DiepteB)/2;
	BeamCut Bm5(ptBCen,vecX, vecY, vecZ,1000, dW-DiepteZ*2,dH-DiepteO-DiepteB);
	Body bdBm5 = Bm5.cuttingBody();
	
	for (int j =0; j<arBmLog.length() ; j=j+1) {
		Beam bmLog = arBmLog[j];
		
		if (arBm.find(bmLog)>=0)  // this log seems to be one of my 2 beams
			continue;
		
		Body bdLog = bmLog.envelopeBody(TRUE, TRUE);
		bdLog.vis(j);
		if( !bdLog.hasIntersection(bdBm5) )
			continue;
		
		Body bdIntersection = bdLog;
		bdIntersection.intersectWith(bdBm5);
		bdIntersection.vis();
		double dIntersection=bdIntersection.lengthInDirection(vecZ);
		double dLog=bdLog.lengthInDirection(vecZ);
//		return;
		if( abs(dLog - dIntersection) < dSplitMargin  ){
			int bSplittedAtThisHeight = FALSE;
			for( int k=0;k<_Map.length();k++ ){
				if( _Map.keyAt(k) == "Split" ){
					Map mapSplit = _Map.getMap(k);
					double dSplitHeight = mapSplit.getDouble("Height");
					if( abs(dSplitHeight - bmLog.ptCen().Z()) < U(2) )
						bSplittedAtThisHeight = TRUE;		
				}
			}
			
			if( bSplittedAtThisHeight ){
				//Apply cut or stretch
				Vector3d vCut = vecY;
				if( vCut.dotProduct(ptBCen - bmLog.ptCen()) < 0 )
					vCut = -vecY;
				
				Cut ct(ptBCen - vCut * .5 * (dW - 2*DiepteZ), vCut);
				bmLog.addTool(ct, _kStretchOnToolChange);
			}
			else{
				//Split beam
				Vector3d vSplit = vecY;
				if( vSplit.dotProduct(bmLog.vecX()) < 0 )
					vSplit = -vecY;
			
				Beam bmSplitted = bmLog.dbSplit(ptBCen + vSplit * .5 * (dW - 2*DiepteZ), ptBCen - vSplit * .5 * (dW - 2*DiepteZ));
				arBmLog.append(bmSplitted);
			
				Map mapThisSplit;
				mapThisSplit.setDouble("Height", bmLog.ptCen().Z());
				_Map.appendMap("Split", mapThisSplit);
			}
		}
		else{
			arBmLog[j].addTool(Bm5);
		}
	}
}








#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`,7!%@#`2(``A$!`Q$!_\0`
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
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHK(UKQ'HWAR#S]8U.ULD*
MNZ":4*T@49;8O5R,CA03R/6@#6Q2UY??_&_P\!*FB66JZW(D>\-:6I6,.<[4
M<OAESCJ%/!XR017/ZI\1/'^K1R1:5IFG:`NQ0)+B87,N[<22I`V`8`&&0]3@
M^B;2'9L]PKF-?\>>%O#,C1:QKEK!,KA&@4F65"5W#=&@+`8YR1CD>HKQB]TO
M6M<DG_X2/Q7J>HP3%"]I&WD0-MQPT:G;CA3P!R,]3FI+'PWHNGX-MIT`97WJ
M[KO96XP0S9(Z5+J(I09V%Q\;[*\=D\-^'M4U5EG:/S9-MM`R@$[@YW$$_+@,
MJG!['@E8E%1[1CY$>ZTE>'P:_P#$O3[TR1Z]I6JP&/;LO[,0A6SU`B`/0=VQ
MR>.AJ[;?%#QM8V\_]I^#;2^>-V*RV-\(E9`.R-O8G@GL3D#&>KC6IRVD#HS6
MZ/8Z6O*3\<--MM/6YU'PQXDM<(IF)M%,:,<`@.SKD9.`2!GT'2MRR^+O@34+
MN.UA\1PH[YP;B*2%.`3R[J%'3N>>G6M$T]B&FMSNJ*S-,UW2-:,O]E:K8WWD
MX,GV6X279G.,[2<9P?R-:=,04444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!115>XN(;6WEN)Y8X8(E+R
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
M**]0Q"BBBF`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!2
MU?\`Y`U__P!>\G_H)KIOAS_R(>F?]M?_`$:]<SJ__(&O_P#KWD_]!-=-\.?^
M1#TS_MK_`.C7KRLU_AKU_P`SIPGQOT.HHHHKPCT0HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*H7&B:5
M=SM/<Z793ROC=)+`C,<#`R2,]!5^BJC*4=A-)[F5_P`(_:*/W<^H1R#E7^WS
M/M/8[68J?H01Z@TTZ7J$?S6^LRN_0B[@CD3'L(Q&<_B1UX[C7HJO:S[BY49!
MCUN$%0FGW9//F>9);X]MNV3/UW#KTXR2M>BG[;R#E\PHHHK(H****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`*XKPM_K?$'_`&&;G_V6NUKC-`'V76?$>GR#
M]ZE^;HLOW=DRAE'U`'/]:[L%]HYL1LC?HHHKL.8****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"L?Q/_R`V_Z^+?\`]')6Q6/XG_Y`;?\`7Q;_`/HY*J'Q
M(3V,JBBBO6,`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`I:O_P`@:_\`^O>3_P!!-=-\.?\`D0],_P"VO_HUZP;F!;JUFMW)"2H4
M8KUP1CBM[X<_\B'IG_;7_P!&O7EYI_"7K_F=.$^-^AU%%%%>">B%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!167_P`)!IZ\S-<6T?>6YM)H8U^KNH4>G)Y.!5JS
MU*QU#?\`8KVVN?+QO\B57VYZ9P>.A_*K=.:U:)4D^I:HHHJ"@HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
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
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`BA<Z'I
M-Y.T]UI=E/*^-TDMNC,<#`R2,]!6#<_#;PQ/`T<=E+;N<8DBG<LO/;<2/;D5
MUM%:QK5(_"V2X1>Z.)?X?3VT$-OI'BC5K*%-V8VE+KR<_*%*`<YSUSFI!IWC
MVVOM\6MZ=>VR]%N8?+W\=PBY&#Z-V'TKLJ*OZS-_%9^J1/LHK;0XY-9\:V?V
MEKWPU;7<<>2CVEP$R!G)"DLS9XP,`^W-9NF:M<:QX\$]UIMQI\PTDH8+A2#Q
M-D$$@$C!ZX'.1VS7H=<?=_\`)3Q_V!O_`&M71AJD92^%)V\S&M%J.YN4445U
M&`4444`%%%%`!1110`4444`%%%%`!1110`4444`%-DC2:)XI45XW4JR,,A@>
MH([BG44`</I;M)I-D[L6=H$+,QR2=HY-6ZI:1_R!K#_KWC_]!%7:]=;'.%%%
M%,`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K.^#G36?^
MV'_M2M&J/P@1HVUM'4JRF`%6&"#^\X-<&8?P'_75&V'_`(J/3Z***^</4"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`*X^[_P"2GC_L#?\`M:NPKDO$0\KQOX;>/Y'F2ZCE9>"Z!`P4^H!Y
M`/>NK!O]Y;U,*_P&S1117H'(%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110!PND?\@:P_Z]X__015VJ6D?\@:P_Z]X_\`T$5=KUX['.%%%%,`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`J+X9?\AGQ1_U\)_Z
M%+4M1_#+_D,^*/\`KX3_`-"EKAS#^`_ZZFV'_BH]%HHHKYL]0****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MKDO$W_([>%/^WO\`]%BNMKDO$W_([>%/^WO_`-%BNG"?Q5\_R9C7_AOY?F;-
M%%%>B<84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'"Z1_R!K#_K
MWC_]!%7:I:1_R!K#_KWC_P#015VO7CL<X4444P"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`&2R>5$9-CN!U"#)QW.._K@<^F353X>ZE96
M&K^(WO+A+9)9T*//\B_>DX);`#<_=//!XX.+U9_PXNY$\::_9@+Y<N^5CCD%
M),#'M\Y_2N/&J]%FM!_O$>DVE[:7\1EL[J"YC#;2\,@<`]<9'?D?G5BJ=WI.
MFW\HEO-/M+B0+M#RP*Y`ZXR1TY/YU!_8-B,!&O8D7[L<5],B*/155P%`[```
M5\[[AZ?O&G167_9VH1?/%K=S)(.BW,$+QGZA%1C^##G'7H5_XGD/_0/O,_\`
M72VV?^C=V?PQCOGA\BZ2"_D:=%9?]HZA%\DNB7,D@ZM;3PO&?H79&/XJ.<]>
MI7^W[$9+K>Q(OWI);&9$4>K,R`*!W)(`I>RGT#F1IT53M-7TV_E,5GJ%I<2!
M=Q2*=7('3.`>G(_.KE2XRCN--/8****D84444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%<EXF_Y';PI_V]_P#HL5UM<EXF_P"1V\*?]O?_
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
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"N6^(W_(AZG_VR_P#1J5U-<M\1O^1#U/\`[9?^C4K7#_Q8^J,Z
MOP/T-6BBBO5.$****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#D9_^
M0YJW_7PG_HF*EI)_^0YJW_7PG_HF*EKU*7P(P>X4445H(****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`*X;X>LL7C;3I9"$C#O'N8X&YHW"
MKGU)X`[UW->>^%/^0C8_]A6S_F]88A7@UY,J#M),^@Z***^4/7"BBB@84444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`45S]IXX\-7LIBBU>!6"[LRAHACZN`,\].M;%G?6=
M_$9;*Z@N8PVTO#('`/7&1WY'YUI*G./Q*Q*E%[,L4445F4%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`5RWQ&_Y$/4_^V7_`*-2NIKEOB-_R(>I_P#;+_T:E:X?
M^+'U1G5^!^AJT445ZIPA1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`<K?H(?$-XBY(ECBN&S_>(9,#VQ$OXD_@RI-4_Y&:?_`*\X/_0Y:CKTZ/\`
M#1A+<****U$%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M<5I?_(UG_L/6_P#Z')7:UQ.E_P#(UG_L/6__`*')6-;X7\QQ^)'N]%%%?)GL
M!1110,****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`ZZ^^'7@V_LY+67POI:QOC)AMEA<8(/
M#H`PZ=CSTZ5S.I?`7P1?&+[-;WVF[,[OLMR6WYQC/FA^F.V.ISGC'J-%?4'B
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
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`%2_L+34[.2TOK2
M"ZMI,;X9XPZ-@@C*G@X(!_"N;U'X9^"M4ME@N/#.G(BN'!MHOL[9P1RT>TD<
M],XZ>@KKZ*`/*M1^`7@J]N4DMQJ-@BJ%,5M<AE)R?F/F*YSSCKC@<=:*]5HH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
-BB@`HHHH`****`/_V8HH
`






#End
