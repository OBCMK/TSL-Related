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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2006 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 060704
* Change: First revision
*
* Revised: Anno Sportel 060821
* Change: Update modulename for each opening
*
*/

Unit(1,"mm");
double dEps = U(0.01);

double dBaseH = U(38);
double dMaxH = U(152);

if(_bOnInsert){
	_Element.append(getElement("Select an element"));
	return;
}

if(_Element.length() == 0)return;

Element el = _Element[0];

_Pt0 = el.ptOrg();

//--------------------------------------------------------------------------------------------------------------------
//                                                             collect packer and transom
Beam arBm[] = el.beam();
Beam arBmPacker[0];
Beam arBmTransom[0];
Beam arBmSupportingBeam[0];
Beam arBmHeader[0];
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	if(bm.hsbId().atoi() == 781){
		arBmPacker.append(bm);
	}
	if(bm.type() == _kSFTransom){
		arBmTransom.append(bm);
	}
	if(bm.type() == _kSFSupportingBeam){
		arBmSupportingBeam.append(bm);
	}
	if(bm.type() == _kHeader){
		int bValidHeader = TRUE;
		for( int j=0;j<arBmHeader.length();j++ ){
			Beam bmHeader = arBmHeader[j];
			if( abs(el.vecX().dotProduct(bm.ptCen() - bmHeader.ptCen())) < U(10) && abs(el.vecY().dotProduct(bm.ptCen() - bmHeader.ptCen())) < U(10) ){
				bValidHeader = FALSE;
				break;
			}
		}
		if( bValidHeader ){
			arBmHeader.append(bm);
		}
	}
}

//--------------------------------------------------------------------------------------------------------------------
//                                                collect all openings and calculatepacker height
double dElVecZ = el.zone(0).dH();
Opening arOp[] = el.opening();
for(int i=0;i<arOp.length();i++){
	Opening op = arOp[i];
	Body bdOp(op.plShape(), el.vecZ() * dElVecZ, 0);
	Point3d ptOpCen = bdOp.ptCen();
	ptOpCen.vis(5);
	bdOp.vis(3);

	double dOpW = op.width();
	
	OpeningSF opSF = (OpeningSF)op;
	double dGapT = opSF.dGapTop();
	double dTransom;
	double dReducePackerL = 0;
	for(int j=0;j<arBmTransom.length();j++){
		Beam bm = arBmTransom[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			dTransom = bm.dD(el.vecY());
						
			//Stretch transom to supporting beam on left and right.
			Beam bmLeft;
			Beam bmRight;
			double dLeft;
			double dRight;
			int bLeftSet = FALSE;
			int bRightSet = FALSE;
			for( int k=0;k<arBmSupportingBeam.length();k++ ){
				Beam bmSupportingBeam = arBmSupportingBeam[k];
				double dDist = el.vecX().dotProduct(bmSupportingBeam.ptCen() - ptOpCen);
				if( dDist<0 ){//Left
					if( !bLeftSet ){
						bLeftSet = TRUE;
						dLeft = dDist;
						bmLeft = bmSupportingBeam;
					}
					else{
						if( (dDist-dLeft) > dEps ){
							dLeft = dDist;
							bmLeft = bmSupportingBeam;
						}
					}
				}
				else{
					if( !bRightSet ){
						bRightSet = TRUE;
						dRight = dDist;
						bmRight = bmSupportingBeam;
					}
					else{
						if( (dRight-dDist) > dEps ){
							dRight = dDist;
							bmRight = bmSupportingBeam;
						}
					}
				}					
			}
			bm.stretchDynamicTo(bmLeft);
			bm.stretchDynamicTo(bmRight);
			
			j = arBmTransom.length();
		}
	}
	
	for( int k=0;k<arBmHeader.length();k++ ){
		Beam bmHeader = arBmHeader[k];
		if( abs(el.vecX().dotProduct(ptOpCen - bmHeader.ptCen())) > 0.5 * dOpW )continue;

		Point3d ptMin = bmHeader.ptRef() + bmHeader.vecX() * bmHeader.dLMin();
		Point3d ptMax = bmHeader.ptRef() + bmHeader.vecX() * bmHeader.dLMax();
		for( int l=0;l<arBmSupportingBeam.length();l++ ){
			Beam bmSupportingBeam = arBmSupportingBeam[l];
			
			if( (el.vecX().dotProduct(bmSupportingBeam.ptCen() - ptMin)*el.vecX().dotProduct(bmSupportingBeam.ptCen() - ptMax))<0 ){
				bmSupportingBeam.stretchDynamicTo(bmHeader);
				dReducePackerL += bmSupportingBeam.dD(el.vecX());
			}
		}
	}
	
	double dPackerH;
	double dPackerL;
	String sModule;
	for(int j=0;j<arBmPacker.length();j++){
		Beam bm = arBmPacker[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			dPackerH = bm.dD(el.vecY());
			dPackerL = bm.dL();
			sModule = bm.module();
			j = arBmPacker.length();
		}
	}
	dPackerL -= dReducePackerL;
	Point3d ptTopOp = ptOpCen + el.vecY() * (0.5 * op.height() + dGapT + dTransom) + el.vecZ() * el.vecZ().dotProduct(el.ptOrg() - ptOpCen);;
	ptTopOp.vis(4);
	if(dPackerH > dMaxH)return;

	//--------------------------------------------------------------------------------------------------------------
	//                                                          remove packer
	for(int j=0;j<arBmPacker.length();j++){
		Beam bm = arBmPacker[j];
		if( abs(el.vecX().dotProduct(ptOpCen - bm.ptCen())) < 0.5 * dOpW ){
			bm.dbErase();
		}
	}
	
	//--------------------------------------------------------------------------------------------------------------
	//                                                       create new packers
	while( int(dPackerH/dBaseH) > 0 ){
		dPackerH = dPackerH - dBaseH;
		
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, dBaseH, dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		ptTopOp = ptTopOp + el.vecY() * dBaseH;
		bmNew.setColor(2); 
		bmNew.setHsbId(86);
	}
	
	if(dPackerH < U(9)){

	}
	else if(dPackerH < U(12)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(9), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
	}
	else if(dPackerH < U(15)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(12), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
	}
	else if(dPackerH < U(18)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
	}
	else if(dPackerH < U(22)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
	}
	else if(dPackerH < U(25)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(12), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		ptTopOp = ptTopOp + el.vecY() * U(12);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(10), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
	}
	else if(dPackerH < U(30)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		ptTopOp = ptTopOp + el.vecY() * U(15);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(10), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);

	}
	else if(dPackerH < U(33)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		ptTopOp = ptTopOp + el.vecY() * U(15);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
	}
	else if(dPackerH < U(36)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		ptTopOp = ptTopOp + el.vecY() * U(18);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(15), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
	}
	else if(dPackerH < U(38)){
		Beam bmNew;
		bmNew.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew.setColor(6); 
		bmNew.setHsbId(57000);
		ptTopOp = ptTopOp + el.vecY() * U(18);
		Beam bmNew2;
		bmNew2.dbCreate(ptTopOp, el.vecX(), el.vecY(), el.vecZ(), dPackerL, U(18), dElVecZ, 0, 1, -1);
		bmNew.setModule(sModule);
		bmNew2.assignToElementGroup(el, TRUE, 0, 'Z');
		bmNew2.setColor(6); 
		bmNew2.setHsbId(57000);
	}
	else{
		reportWarning(T("\n"+scriptName()+"\nInvalid packer height!\nContact hsbSOFT N.V: as@hsb-cad.com."));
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
M%`!0`4`%`!0`4`+@C&1UH``">@S0`E`!0`4`%`!0`4`%`"X(QD=:`$H`*`"@
M!P1BI8*2!U(%`#:`%P3G`Z4`)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`H!/09H`2@`H`*`"@`H`4@@X(P10`E`"X(QD=:`$H`*`"@`H`?)]R/_`'?Z
MF@`B^^?]UOY&@!JJ6/\`,GM0`[8O_/5/R/\`A0`W'S8'/.!CO0`[RQWE0'\?
M\*`&D%3@]:`$H`*`'R?<C_W?ZF@!%7=GD`#J30`I3CY75L=AG^H%`#*`))25
MF8`XVG"X[8H`83N;L,_E0!*B+MD_>+]WT/J/:@"-E"XPX;Z9_J!0`V@`H`>L
M99=V0!G&2?\`/^?:@`,;!<D?AW';^?'^10`U5+'^9/:@!WE@_==6/H,\_F*`
M&JI8X'H3^7-`"4`*5("D_P`0S_2@!P3CYG5<]CG^@-`",H`X=6]AG^HH`%3(
MR2%'J:`%*8&58,!UQGC\P*`&4`%`#XOOG_=;^1H``F1EF"@],YY_(&@!I!4X
M/6@`92K%3U!Q0`;3M+=@0/Y_X4`."@C)D4>QS_A0`^91YLA\Q<[CQS_A0!&J
MALY<+]<_T!H`D=%VQ_O%^[Z'U/M0!%CYL#GG`QWH`=Y8[RH#^/\`A0`R@`H`
M>_W(_P#=Q^IH`(OO$]@I_D:`$5L9!&5/4?Y[T`.'EL=H5@3T.<_IB@`AXEP>
M>".#UX-`"9B_N/\`]]#_``H`:S%C_(#M0`E`!0`]_N1_[N/U-`#@5\@;@3AC
MT.,<#V-`#=ZKRBD-ZDYQ^@YH`:K,IRK$'V-`$LTDGFR+O;&XC&:`(:`'Q_=D
M'<K_`%%`#2"`">AZ4`)0`4`//^H7_>/\A0`Y&W29QCY"/R7%`#5_U+_[P/\`
M.@!H!)P!DF@"7(-S)@YSNQ[Y!H`B`+'`ZT`/E`"Q@'(V]?Q-`";U;EU);U!Q
MG]#S0`,HVAER!G&#_GG_`#[9`'$IY<>Y6/!&0V.Y]C0`TLH'R*1GJ2<_T'^?
MQH`90`4`208\SGIM;/Y&@!KYW98YST(Z'_/Z=*`%D^[&.X7^IH`)O]<_NQ-`
M#BNV!@3\VX9'IP?UH`BH`DE!,TA'3)/X4`1T`2."5BP,\8X]<F@`B&)".^&'
MZ&@".@`H`*`'*Y7.,<]B,_SH`60MN*-C@_P@#^5``A95+#;C('(!]?6@`,C$
M8^4?10/Z4`,H`?YK=]I]RH/]*`&4`%`!0`H)`([&@`5BIR/U&:`'$LZ$G;@$
M#A0/7T%`#*`%8EF+'J3DT`)0`H)!R#@B@`)+')ZT`)0`I4@*3_$,_P!*`#)V
MA>P.:``$J<CTQ0``E3D=:`'L[A1]T;AV4#V]*`(Z`'F1F&"1SUX&3]3WH`:2
M2`#V&!0`[S6]$_[X'^%`#68L<G]!B@!5<KG&.>Q&?YT`#,6QG''H`/Y4`-H`
M*`%!*G(],4`*KLHP,8]P#_.@!"23DG)-`#A(RC`(XZ<#(^A[4`-R=I7L3F@!
M*`%W$J%SP.U`"4`*&*@@'`/6@!*`'^:W?:?<J#_2@!E`!0`\&/'S*Q/LV/Z4
M`/F,?FR?*V=QYW?_`%J`&H"T3`==P_D:`$Q']W)S_>[?EC/^<X[4`($.\H>"
M,Y]L=:`%S%_=<^^X#^E`".NT]<@C(_S_`)_*@!M`!0`_9E4V\ECC'O\`Y(H`
M<T8$CC.5`R#_`"_F*`$0%HF`Z[A_(T`)B/[N3G^]V_+&?\YQVH`0(=Y0\$9S
M[8ZT`+F+^ZY]]P']*`$==IZY!&1_G_/Y4`.(1#M<,6'7!QC]#_G\Z`$91M#+
MD#.,'_//^?;(`2?<C_W?ZF@!E`!0`Y2HSN!/T./Z&@"1S'MCRK?=_O>Y]J`(
MPNYL+P/?L*`%S%_=<^^X#^E`",NW'.01D&@!M`!0`\&/'S*Q/LV/Z4`.(CV9
MVL"?N_-U_3I_GUP`,5006;[H]._^?\^E`"_NSP`R^Y.?Z4`($.\H>",Y]L=:
M`%S%_=<^^X#^E`",NW'.01D&@![Q+YC(K<J3UZ8_^M^O;MD`:RC;N4DC.#G_
M`#W_`,^I`&4`%`!0`4`%`!0`4`%`!0!+(`S-)GY6)(_P_P`?_KC(`BDB!\'J
MR_UH`CH`F+!;IR?5AT]<B@!<3=H@?<1@_P!*`(223DG)-`"4`%`$T)`5L]5^
M8>W;^9'Y<T`!(^S@_P`1^7ZXY_\`B?R]*`&J2('P>K+_`%H`CH`F+!;IR?5A
MT]<B@!<3=H@?<1@_TH`A)).2<DT`3L9'8M&@92<@A`?SXZT`0N6W8<8([8QC
M\*`%;YHU(_A&#^9_Q_SQ0`R@`H`*`),;T3!`VC!SVY)S^OY_49`$0A7//!!&
M?J,4`'DR=HV/N!F@`D(PJYSM&#CZD_UH`90`4`2I$Q7?L9AV`'7_`.M_^H>H
M`$:.4Y9D;Z[:`$3YD9!]XD$>^,_KS0`>5(/O*5'<D8`H`=O!G9N@;=^&<T`-
M\F3M&Q]P,T`$A&%7.=HP<?4G^M`"RDK/(1_>(H`0?ZAO]X?R-`"*NX,<_=&?
MU`_K0`V@`H`*`"@`H`*`"@`H`*`"@`H`*`"@![@!4([KD_F:`&4`%`!0`^4!
M974=`Q`H``!Y3-W#`?SH`90`4`%`!0`4`%`!0`4`..W8/[V3GZ<8_K0`V@!Z
M`%7)[+D?F*`&4`/B`:5%/0L`:`!`"KD]ER/S%`#*`"@`H`*`"@![@!4([KD_
MF:`&4`%`!0`4`/`'E,W<,!_.@!NX[0O0?S_S_GO0`Z,!F(/]TG]#0`R@`H`*
M`"@`H`*`),F-$V$@L,DCKU(_I_GB@!'^9%<_>)(/OC'Z\T`.3'DON/`8=._7
M_/\`G%`#?-;IGY?[O;_/Z]^M`#M@$[+U"[OQQF@!OFL>')9?3_#T_P`]N*`'
M3#:(QU&WTQW-`$5`!0`\22*,*[`>@-`#YI)/-D7>V-Q&,T`(F/)?<>`PZ=^O
M^?\`.*`&^:W3/R_W>W^?U[]:`'",?:&3J`3U/IF@!V9NTH'L)`/ZT`1.06^7
M\<=#_G_..@`&T`%`$K.5CC``Y7G/?D_Y_P#U"@!>"[1C!0`XQ[`\_CW_`/K#
M``P_ZA?]X_R%`#F9HR%1BO`)P>N1G_/_`.N@!5PT<K`8.T`C''4?YQ^7L`-!
M*1AE.&)(SZ8Q_C_GF@!\)\R9-V2P8'/7/U_Q_/CH`1Q_<D_W?ZB@`B4,^#Z$
M]?09H`DS-VE`]A(!_6@")R"WR_CCH?\`/^<=``-H`*`)FPL<3$9.T@#''4_Y
MQ^?N`(K-(2KL6X)&3TP,_P"?_P!5`#1_J&_WA_(T`-`).`,DT`/E)6X<J2#N
M/(H`<)9/)8^8V=P[_6@")F9CEF)/N:`)8I9"QS(Q^5N_L:`(VD=AAG8CW-`#
MLF-$V$@L,DCKU(_I_GB@!59I"5=BW!(R>F!G_/\`^J@`3'DON/`8=._7_/\`
MG%`$5`!0`\%64!\C'0@9_P`/\_H`!92NW!VCH>^?_K_I^>0!`P\ME[D@_P`_
M\:`&T`/:3]\SKT)/!]#0`9C7E<D]@1P/\?R']*`!WW!>N0.2?J3_`%H`90`4
M`%`#V<'+8^<]?3Z_4_IV[8`$##RV7N2#_/\`QH`;0`]I/WS.O0D\'T-`!B+^
M\X]MH/\`6@!E`!0`4`.9@50#^$8_4F@`1@K$GT(_,8H`"P\M5[@D_P`O\*`%
MRK8WD@@8R!G/ZC_/Z@"^8-K+C`(P!^(/]/\`(H`16!7:V<9R".W^?\^X`Y'5
M'7;G:""3W/\`G_/;``Q6VYXR",$4``;:V5Y'OW%`"XB_O./;:#_6@!E`!0`4
M`2>8-JKC(`P1^)/]?\B@!,JN=A))&,D8Q^I_S^@`BL`"K?=/IV_S_GUH`4E5
M&$R<]21C_'_/'KD`21@TC,.A)-``K``JWW3Z=O\`/^?6@!&()X&`.E``K%6R
M*`%8KC"CCKD]?\_SZ^P`%!5E`?(QT(&?\/\`/Z`!E5SL))(QDC&/U/\`G]`!
M`P\ME[D@_P`_\:`&T`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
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
.0`4`%`!0`4`%`!0`_]D`
`




#End
