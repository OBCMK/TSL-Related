#Version 7
#BeginDescription
Version 1.0    28.03.2006    th@hsbCAD.de
EN
   - creates BOM for total weight and volume of an element in paperspace
   - requires density definition in an external xml file, use hsbDensityDefinition
     to create this file
DE
   - erzeugt eine Gewichts- und Volumnelistze eines Elementes im Papierbereich
   - erfordert eine externe Datei zur Festlegung des spezifischen Gewichts. 
     Verwenden Sie 'hsbDensityDefinition' um diese Datei zu erzeugen.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

String sMatList[0];
double dSpezWeight[0];
PropString sPath (0, "", T("Path"));
sPath.setDescription(T("Path seperators must be given as double backslash '\\' !"));
_Map.readFromXmlFile(sPath);
for (int i = 0; i < _Map.length(); i++)
{
	String sMyMat = _Map.keyAt(i);
	sMyMat.makeUpper();
	sMatList.append(sMyMat);
	dSpezWeight.append(_Map.getDouble(i));
}


PropDouble dCharSize(0,1.7,T("character size"));
//PropDouble dColWidth(1,U(20),T("column width"));

PropString sHeader(1,T(""),T("Table headHeightder"));
String sArNY[]={T("No"),T("Yes")};
//PropString propAngle(7,sArNY,T("Show angles"),0);

int nArZone[] = {5,4,3,2,1,0,-1,-2,-3,-4,-5};
PropInt nZone(0,nArZone,T("Zone"),0);
PropInt nColor (1,8,T("Header Color"));
PropInt nColorIndex(2,11,T("Color"));
//PropInt propTextHeight(8,10,"Text height

String sHeaderNames[] = {T("Material"), T("Weight [kg]"), T("Volume [m3]")};


PropDouble dMat(3, U(10), T("Column Width") + " " + sHeaderNames[0]);
PropDouble dWeight(4, U(15), T("Column Width") + " " + sHeaderNames[1]);
PropDouble dVolume(5, U(15), T("Column Width") + " " + sHeaderNames[2]);

PropDouble dWinWeight(6, U(30), T("Opening weight") + " kg/m²");

int dAllWidth[] = {dMat, dWeight, dVolume};


if (_bOnInsert) {
    _Pt0 = getPoint(T("Select upper left point of rectangle")); // select point
  Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
   showDialog();
  _Viewport.append(vp);
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

if (nColor > 255 || nColor < 0) nColor.set(93);
if (nColorIndex > 255 || nColorIndex < 0) nColorIndex.set(12);

Display dp(nColor); // use color of entity for frame
dp.textHeight(U(dCharSize));

if (sPath == "")
{
	reportNotice("\n" + T("Please specify location of density table") + "\n" +
	 				T("If no density table has been created yet, use 'hsbDensityDefinition' to create one"));	
	dp.draw(scriptName() + ": " + T("missing density definition") ,_Pt0,_XW,_YW,1,1);
	return;
}


if (_bOnDebug) {
// draw the scriptname at insert point
dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

/////////////////////////

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

Point3d ptIns = _Pt0;



double dBO = U(dCharSize/3);

// write table header
	dp.draw(sHeader, ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);

// get total width
	double dTotalWidth;
	int nNumCols;
	for (int i = 0; i < sHeaderNames.length(); i++){
			dTotalWidth = dTotalWidth + dAllWidth[i] + 2 * dBO;
			nNumCols++;
	}

	PLine pl(_ZW);
	pl.addVertex(ptIns);
	pl.addVertex(ptIns + _XW * (dTotalWidth));
	pl.addVertex(ptIns + _XW * (dTotalWidth) - _YW * (dCharSize  + 2* dBO));
	pl.addVertex(ptIns - _YW * (dCharSize  + 2 * dBO));
	pl.close();
	dp.draw(pl);

// set vertical transformation
	CoordSys cs;
	cs.setToTranslation(-_YW * (dCharSize  + 2 * dBO));

// write header
	ptIns.transformBy(-_YW * (dCharSize  + 2 * dBO));
	// draw box around the header
	  pl.transformBy(cs);
	  dp.draw(pl);
	// draw vertical line
	  PLine  pl2(ptIns, ptIns - _YW * (dCharSize  + 2 * dBO));

	for (int i = 0; i < sHeaderNames.length(); i++){
		dp.draw(sHeaderNames[i], ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
		ptIns.transformBy(_XW * (dAllWidth[i]  + 2 * dBO));
		pl2.transformBy(_XW * (dAllWidth[i]  + 2 * dBO));
		dp.draw(pl2);
	}
	// bring ptIns back to start
	ptIns.transformBy(-_XW * dTotalWidth);	
	pl2.transformBy(-_XW * dTotalWidth);

// declare totals
	double dTotWeight;
	double dTotVolume;


// write windows
	Opening op[0];
	op = el.opening();
	double dOpArea;
	for (int i = 0; i < op.length(); i++){
		dOpArea = dOpArea  + op[i].plShape().area() / U(1000) / U(1000);
	}
	
	if (op.length() > 0 && dWinWeight > 0) {
		dTotWeight = dOpArea * dWinWeight;
		pl2.transformBy(-_YW * (dCharSize  + 2 * dBO));
		ptIns.transformBy(-_YW * (dCharSize  + 2 * dBO));
		// draw box around the header
	  	pl.transformBy(cs);
	  	dp.draw(pl);

   	  	dp.draw(T("Openings"), ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	dp.draw(pl2);

   	 	dp.draw(dTotWeight , ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	  	dp.draw(pl2);

		// bring ptIns back to start
		ptIns.transformBy(-_XW * dTotalWidth);	
		pl2.transformBy(-_XW * dTotalWidth);

		pl2.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
		ptIns.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
	}

	
// scan all genbeams
	GenBeam gb[0];
	gb = el.genBeam();

	String sLocMatList[0];
	double dLocWeight[0];
	double dLocVol[0];

	for (int i = 0; i < gb.length() ; i++) {
		String sLocMat = gb[i].name("material");
		sLocMat.makeUpper();
		int bMatFound = FALSE;
		for (int j = 0; j < sMatList.length() ; j++) {			
			if (sLocMat == sMatList[j]){
				// check if material is in local array				
				for (int k=0; k<sLocMatList.length();k++){
					String sMatIs = sLocMatList[k];
					if (sLocMatList[k] == sLocMat){
						bMatFound = TRUE;
						dLocVol[k] = dLocVol[k] + (gb[i].volume() / U(1000) / U(1000)/ U(1000));
						dLocWeight[k] = dLocWeight[k] + (dSpezWeight[j] * gb[i].volume() / U(1000) / U(1000) /U(1000));
						k=sLocMatList.length();
						j=sMatList.length();
					}
				} // next k
				if (bMatFound == FALSE){
					String sNewMat = gb[i].name("material");
					sNewMat.makeUpper();
					sLocMatList.append(sNewMat);
					dLocVol.append(gb[i].volume() / U(1000) / U(1000)/U(1000));
					dLocWeight.append(dSpezWeight[j] * (gb[i].volume() / U(1000) / U(1000)/U(1000)));
					j=sMatList.length();

				}// end if bMatFound
			}// end sLocMat
		}// next j
	}// next i

// write all beams


	for (int i = 0; i < sLocMatList.length(); i++){
		pl2.transformBy(-_YW * (dCharSize  + 2 * dBO));
		ptIns.transformBy(-_YW * (dCharSize  + 2 * dBO));
		
		// draw box
	  	  pl.transformBy(cs);
	 	  dp.draw(pl);

   	  	dp.draw(sLocMatList[i], ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	dp.draw(pl2);

		String  sTxt;
		sTxt.formatUnit(dLocWeight[i],2,1);
   	  	dp.draw(sTxt, ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	 	dp.draw(pl2);

		sTxt.formatUnit(dLocVol[i],2,2);
   	  	dp.draw(sTxt, ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
	 	dp.draw(pl2);

		// bring ptIns back to start
		ptIns.transformBy(-_XW * dTotalWidth);	
		pl2.transformBy(-_XW * dTotalWidth);

		dTotWeight = dTotWeight + dLocWeight[i];
		dTotVolume = dTotVolume + dLocVol[i];
	}

// draw insulation
	double dVolumeZone0 = el.plEnvelope().area() * el.zone(0).dH() / U(1000) / U(1000) / U(1000);
	double dOpVol = dOpArea * el.zone(0).dH() / U(1000);
	dVolumeZone0 = dVolumeZone0 - dOpVol;
	double dVolBeams;
	Beam bm[0];
	bm = el.beam();
	for (int i = 0; i < bm.length(); i++)
		dVolBeams = dVolBeams + bm[i].volume()  / U(1000) / U(1000) / U(1000);
	double dVolInsulation = dVolumeZone0 - dVolBeams;

		pl2.transformBy(-_YW * (dCharSize  + 2 * dBO));
		ptIns.transformBy(-_YW * (dCharSize  + 2 * dBO));
		
		// draw box
	  	  pl.transformBy(cs);
	 	  dp.draw(pl);

   	  	dp.draw(T("Insulation"), ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	dp.draw(pl2);

		String  sTxt;
		sTxt.formatUnit(dVolInsulation * dSpezWeight[0],2,1);
   	  	dp.draw(sTxt, ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	 	dp.draw(pl2);

		sTxt.formatUnit(dVolInsulation,2,2);
   	  	dp.draw(sTxt, ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
	 	dp.draw(pl2);	

		// bring ptIns back to start
		ptIns.transformBy(-_XW * dTotalWidth);	
		pl2.transformBy(-_XW * dTotalWidth);

		dTotWeight = dTotWeight + dVolInsulation * dSpezWeight[0];
		dTotVolume = dTotVolume + dVolInsulation ;


// draw total
		pl2.transformBy(-_YW * (dCharSize  + 2 * dBO));
		ptIns.transformBy(-_YW * (dCharSize  + 2 * dBO));
		
		// draw box
	  	  pl.transformBy(cs);
	 	  dp.draw(pl);

   	  	dp.draw(T("Sum"), ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[0]  + 2 * dBO));
	 	dp.draw(pl2);


		sTxt.formatUnit(dTotWeight,2,1);
   	  	dp.draw(sTxt, ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[1]  + 2 * dBO));
	 	dp.draw(pl2);

		sTxt.formatUnit(dTotVolume,2,2);
   	  	dp.draw(sTxt, ptIns + (_XW - _YW)* dBO, _XW, _YW, 1 , -1);
	  	ptIns.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
	 	pl2.transformBy(_XW * (dAllWidth[2]  + 2 * dBO));
	 	dp.draw(pl2);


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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"@$D`=30`E`"@$G`ZT`)0`_P`IN^%^
MK`5/,@$9&7DCCU'(III@"J6SC`P,G-#=@%\O_;3\Z+@(RE>HZT)W`;3`*`"@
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
=4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0``_]D4
`


#End
