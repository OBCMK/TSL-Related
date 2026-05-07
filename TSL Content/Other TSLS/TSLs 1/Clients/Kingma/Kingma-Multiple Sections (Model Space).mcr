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
* Revised: Anno Sportel 060419
* Change: First revision
*
* Revised: Anno Sportel 060523
* Change: Erase previously attached tsl's
*
*/

double dEps = Unit(0.01,"mm");

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("Selecteer één of meerdere elementen"), Element());
	if( ssE.go() ){
		Element arEl[] = ssE.elementSet();
		for( int i=0;i<arEl.length();i++ ){
			Element el = arEl[i];
			
			if( el.bIsA(ElementWallSF()) ){
				_Element.append(el);
			}
		}
	}
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

double dRegion = U(500);

//Default parameters for tsl
String strScriptName = "Kingma-Section (Model Space)"; // name of the script

Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);

Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];

int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

int arNBmTypeTopPlate[] = {
	_kSFTopPlate,
	_kSFAngledTPLeft,
	_kSFAngledTPRight,
	_kTopPlate
};

int arNBmTypeBottomPlate[] = {
	_kSFBottomPlate
};

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	TslInst arTslAttached[] = el.tslInst();
	for( int i=0;i<arTslAttached.length();i++ ){
		TslInst tslAttached = arTslAttached[i];
		
		if( tslAttached.scriptName() == strScriptName ){
			tslAttached.dbErase();
		}
	}
	
	vecUcsX = el.vecX();
	vecUcsY = el.vecY();
	
	Beam arBm[] = el.beam();
	
	Beam arBmTopPlate[0];
	Beam arBmBottomPlate[0];
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( arNBmTypeTopPlate.find(bm.type()) != -1 ){
			arBmTopPlate.append(bm);
		}
		else if( arNBmTypeBottomPlate.find(bm.type()) != -1 ){
			arBmBottomPlate.append(bm);
		}
		else{
			//nothing
		}
	}	
	
	Point3d ptTopPlate;
	Beam bmTopPlate;
	double dTopPlate;
	int bDistTopPlateSet = FALSE;
	for( int i=0;i<arBmTopPlate.length();i++ ){
		Beam bm = arBmTopPlate[i];
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		double dDist = el.vecY().dotProduct(ptMax - el.ptOrg());
		if( el.vecY().dotProduct(ptMin - ptMax) > 0 ){
			dDist = el.vecY().dotProduct(ptMin - el.ptOrg());
		}
		
		if( !bDistTopPlateSet ){
			dTopPlate = dDist;
			ptTopPlate = bm.ptCen();
			bmTopPlate = bm;
			bDistTopPlateSet = TRUE;
		}
		else{
			if( (dDist - dTopPlate) > dEps ){
				dTopPlate = dDist;
				ptTopPlate = bm.ptCen();
				bmTopPlate = bm;
			}
		}
	}
	//Topplate found: Insert tsl to create section
	if( bDistTopPlateSet ){
		lstBeams.setLength(0);
		lstBeams.append(bmTopPlate);
		lstPoints.setLength(0);
		lstPoints.append(ptTopPlate);
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	
	//Bottom Plate.			
	Point3d ptBottomPlate;
	Beam bmBottomPlate;
	double dBottomPlate;
	int bDistBottomPlateSet = FALSE;
	for( int i=0;i<arBmBottomPlate.length();i++ ){
		Beam bm = arBmBottomPlate[i];
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		double dDist = el.vecY().dotProduct(ptMax - el.ptOrg());
		if( el.vecY().dotProduct(ptMin - ptMax) > 0 ){
			dDist = el.vecY().dotProduct(ptMin - el.ptOrg());
		}
		
		if( !bDistBottomPlateSet ){
			dBottomPlate = dDist;
			ptBottomPlate = bm.ptCen();
			bmBottomPlate = bm;
			bDistBottomPlateSet = TRUE;
		}
		else{
			if( (dDist - dBottomPlate) > dEps ){
				dBottomPlate = dDist;
				ptBottomPlate = bm.ptCen();
				bmBottomPlate = bm;
			}
		}
	}
	//Bottomplate found: Insert tsl to create section
	if( bDistBottomPlateSet ){
		lstBeams.setLength(0);
		lstBeams.append(bmBottomPlate);
		lstPoints.setLength(0);
		lstPoints.append(ptBottomPlate);
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
}

eraseInstance();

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
M%`!0`4`%`!0`4`%`#2ZJ,E@!G&2:`%!!&0<@T`+0`F0,9/6@`R,XSS0`M`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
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
M%`!0`4`%`!0`4`%`!0`A[4F,"!Z4`+3$%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`(>HI`!Z4,!:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M"'J*0`>E#`6F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`AZBD`'I0P
M%I@%`!0`4`%`"4FTMP#(HYEW`,BCF7<`R*.9=P#(HYEW`,BCF7<`R*.9=P#(
MHYEW`,BCF7<`R/6BZ`6F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`AZBD`'I0P%I@%`!0`4`%`"=Z77[_`-`%I@%`
M!0`4`%`!0`4`%`"=Z74`]:`%I@%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`AZBD`'I0P%I@%`!0`4`%`"=Z77[_T`6F`
M4`%`!0`4`%`!0`4`)WI=0#UH`6F`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`"'J*0`>E#`6F`4`%`!0`4`)WI=?O_0!:
M8!0`4`%`!0`4`%`!0`G>EU`/6@!:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(>HI`!Z4,!:8!0`4`%`!0`G>EU^_\`
M0!:8!0`4`%`!0`4`%`!0`G>EU`/6@!:8!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(10`8]S2`6F`4`%`!0`4`)2:N`?
MC19]_P`O\@#\:+/O^7^0!^-%GW_+_(`_&BS[_E_D`?C19]_R_P`@#\:+/O\`
ME_D`?C19]_R_R`/QHL^_Y?Y`&/>BWF`4P%H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
8`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/_9
`


#End
