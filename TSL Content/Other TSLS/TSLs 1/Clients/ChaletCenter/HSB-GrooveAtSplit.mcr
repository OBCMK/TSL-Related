#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.12.2009  -  version 1.04

This TSL places a groove on both sides of a split in a beam of an element.
Use it in combination with the 'Log split Wall' command, select 'TSL (macro)' in the 'Automatic wall splitting' tab and load this TSL in the 'TSL connections' tab.







#End
#Type E
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL places a groove on both sides of a split in a beam of an element.
/// Use it in combination with the 'Log split Wall' command, select 'TSL (macro)' in the 'Automatic wall splitting' tab and load this TSL in the 'TSL connections'/// </summary>

/// <insert>
/// Inserted through the 'Log split Wall' command.
/// </insert>

/// <remark Lang=en>
/// This tsl can work together with HSB-SplitLocator. Split locations are stored in the locator and automatically inserted again on generation.
/// </remark>

/// <version  value="1.04" date="17.12.2009"></version>

/// <history>
/// AS - 1.00 - 31.08.2009 - Pilot version
/// AS - 1.01 - 01.09.2009 - Allow split locations to move: update split locator
/// AS - 1.02 - 02.09.2009 - Change defaults
/// AS - 1.03 - 09.09.2009 - Update after change in split order in the splitLocator
/// AS - 1.04 - 17.12.2009 - Make this a general one
/// </history>

double dEpsVector = Unit(1,"mm");

PropDouble dWidthBmCut(0, U(8,.3), T("|Width|"));
PropDouble dDepthBmCut(1, U(4,1.2), T("|Depth|"));

if( _Beam.length() != 2 ){
	eraseInstance();
	return;
}

//Selected beams
Beam bmLeft = _Beam[0];
bmLeft.envelopeBody().vis(1);
Beam bmRight = _Beam[1];
bmRight.envelopeBody().vis(5);

//CoordSys
CoordSys csBm = bmLeft.coordSys();
Vector3d vxBm = bmLeft.vecX();
Vector3d vzBm = _ZW;
Vector3d vyBm = vzBm.crossProduct(vxBm);

// Find the element. 
// This is needed to add this split location to the splitLocator, which should be attached to the element
Element el = bmLeft.element();

int bPointAddedToSplitLocator = FALSE;
if( _Map.hasInt("AddedToSplitLocator") ){
	bPointAddedToSplitLocator = _Map.getInt("AddedToSplitLocator");
}

// check if _Pt0 is moved
int bUpdateLocator = FALSE;
Point3d ptPrevious;
if( _Map.hasPoint3d("Pt0") ){
	ptPrevious = _Map.getPoint3d("Pt0");
	if( abs(vxBm.dotProduct(ptPrevious - _Pt0)) > dEpsVector ){
		// point is moved... update split locator
		bUpdateLocator = TRUE;
	}
}
else{
	_Map.setPoint3d("Pt0", _Pt0, _kAbsolute);
}

// update the point in the locator
if( bUpdateLocator ){
	if( el.bIsValid() ){
		// find the split locator
		TslInst arTsl[] = el.tslInst();
		int bSplitLocatorFound = FALSE;
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl  = arTsl[i];
			if( tsl.scriptName() == "HSB-SplitLocator" ){//Locator found
				bSplitLocatorFound = TRUE;
				
				Map mapSplitLocations = tsl.map();
				// compare points with stored point
				
				for( int j=0;j<mapSplitLocations.length();j++ ){
					// only accept the key Split
					if( mapSplitLocations.keyAt(j) != "Split" && !(mapSplitLocations.hasPoint3d(j)) )
						continue;
					
					Point3d pt = mapSplitLocations.getPoint3d(j);
					if( (pt - ptPrevious).length() < dEpsVector ){
						mapSplitLocations.appendPoint3d("Split", _Pt0);
						mapSplitLocations.removeAt(j, FALSE);
						tsl.setMap(mapSplitLocations);
						tsl.transformBy(_XW * 0);
						break;
					}
				}				
			}
		}
		_Map.setPoint3d("Pt0", _Pt0, _kAbsolute);
	}
	else{
		reportWarning(TN("|Invalid element found!\nSplit location is not stored!|"));
	}	
}

if( !bPointAddedToSplitLocator ){

	if( el.bIsValid() ){
		// find the split locator
		TslInst arTsl[] = el.tslInst();
		int bSplitLocatorFound = FALSE;
		for( int i=0;i<arTsl.length();i++ ){
			TslInst tsl  = arTsl[i];
			if( tsl.scriptName() == "HSB-SplitLocator" ){//Locator found
				bSplitLocatorFound = TRUE;
				
				Map mapSplitLocations = tsl.map();
				mapSplitLocations.appendPoint3d("Split", _Pt0, _kAbsolute);
				tsl.setMap(mapSplitLocations);
				tsl.transformBy(_XW * 0);
				break;
			}
		}
		
		// check if the splitlocator was found
		if( !bSplitLocatorFound ){
			// add the split locator
			/// tsl attributes
			String strScriptName = "HSB-SplitLocator"; // name of the script
			Vector3d vecUcsX(1,0,0);
			Vector3d vecUcsY(0,1,0);
			Beam lstBeams[0];
			Element lstElements[1];
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			
			lstElements[0] = el;
			
			Map mapSplitLocation;
			mapSplitLocation.setPoint3d("Split", _Pt0, _kAbsolute);
			
			// ... and insert the split tsl
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
							lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapSplitLocation ); // create new instance
			tsl.transformBy(_XW * 0);
			// added to split locator
			_Map.setInt("AddedToSplitLocator", TRUE);
		}	
	}
	else{
		reportWarning(TN("|Invalid element found!\nSplit location is not stored!|"));
	}		
}

//beamHeight
double dBmH = bmLeft.dD(vzBm);

//Apply beamcut to both beams
BeamCut bmCut(_Pt0 - vxBm * dDepthBmCut, vxBm, vyBm, vzBm, 2 * dDepthBmCut, dWidthBmCut, 2 * dBmH, 1, 0, 0);
bmLeft.addTool(bmCut);
bmRight.addTool(bmCut);

//Display
Display dp(-1);
dp.draw(PLine(_Pt0 - vzBm * .5 * dBmH, _Pt0 + vzBm * .5 * dBmH));

if( bmLeft.element().bIsValid() ){
	Element el=bmLeft.element();
	
	assignToElementGroup(el, TRUE, 0, 'T');
	
	Map itemMapFixing= Map();
	itemMapFixing.setString("DESCRIPTION", "Groove used to calculate the silicone");
	itemMapFixing.setString("POSNUM", "");
	itemMapFixing.setString("LENGTH", "");
	itemMapFixing.setString("WIDTH", "");
	itemMapFixing.setString("THICKNESS","");
	itemMapFixing.setString("DIAMETER","");
	itemMapFixing.setString("QUANTITY",1); 
	itemMapFixing.setString("MATERIAL","");
	itemMapFixing.setString("ARTICLENUMBER","");
	ElemItem itemFixing(1, "Groove", _Pt0, el.vecZ(), itemMapFixing);
	itemFixing.setShow(_kNo);
	el.addTool(itemFixing);
}










#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&3`6@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#Y_HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`+FFZ3J6LW#6^EZ?=WTZH7:.UA:5@N0,D*
M"<9(&?<57G@FM;B6WN(I(9XG*21R*59&!P00>00>,5ZY^SC_`,E#U#_L%2?^
MC8J\OUW4_P"V_$.IZMY/D_;KN6Y\K=NV;W+;<X&<9QG`H`/["UC^Q_[7_LJ^
M_LS_`)_?L[^3][;]_&W[W'7KQ6?7M&LWUQ:?LK^'H8)-D=WJ#PSC:#O02SR`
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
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
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#__
!V:*`
`

#End
