#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.05.2010  -  version 1.5






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a overhang with a sharp cut.
/// </summary>

/// <insert>
/// Select beams for overhang, select insertion point
/// </insert>

/// <remark Lang=en>
/// This tsl uses the Byggma-SteelBeamConnection
/// </remark>

/// <version  value="1.05" date="17.05.2010"></version>

/// <history>
/// AS - 1.00 - 02.10.2008	- Pilot version
/// AS - 1.01 - 12.11.2008	- Toolpalette code added; Assigned to elementGroup
/// AS - 1.02 - 13.11.2008	- Export overhang to element as an ElemItem, with articleNumber
/// AS - 1.03 - 14.11.2008	- Store state in dwg, do not recalc at dwgin
/// AS - 1.04 - 07.02.2010 	- Repalce DoubleCut with ParHouse
/// AS - 1.05 - 17.05.2010 	- Set it to be a rounded corner
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

double dSymbolSize = U(50);

//Properties
PropDouble dVerticalRemainingHeight(0, U(125), T("|Vertical remaining height|"));
PropDouble dHorizontalLengthOfCut(1, U(500), T("|Horizontal length of cut|"));

PropString sArticleNumber(0, "", T("|Articlenumber|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more beams|"), Beam());
	if (ssE.go()) {
		Beam arSelectedBeams[] = ssE.beamSet();

		//insertion point
		_Pt0 = getPoint(T("|Select an insertion point|"));
		
		String strScriptName = "Byggma-Overhang with sharp cut"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[0];
		
		Point3d lstPoints[1];
		lstPoints[0] = _Pt0;
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedBeams.length();i++ ){
			Beam selectedBm = arSelectedBeams[i];
			
			lstBeams.setLength(0);
			lstBeams.append(selectedBm);
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

//Check if there is a valid beam present
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected beam
Beam bm = _Beam[0];
if( !bm.bIsValid() ){
	eraseInstance();
	return;
}

Element el = bm.element();
if( !el.bIsValid() ){
	eraseInstance();
	return;
}
assignToElementGroup(el, TRUE, 0, 'E');

//CoordSys of beam
Point3d ptOrgBm = bm.ptCen();
Vector3d vxBm = bm.vecX();
if( vxBm.dotProduct(_ZW) < 0 ){
	vxBm = -bm.vecX();
}
Vector3d vzBm = bm.vecD(_ZW);
if( vzBm.dotProduct(_ZW) < 0 ){//Not sure if this test is really needed; just to be sure
	vzBm = -vzBm;
}
Vector3d vyBm = vzBm.crossProduct(vxBm);

//CoordSys world aligned to beam
Vector3d vyW = vyBm;
Vector3d vzW = _ZW;
Vector3d vxW = vyW.crossProduct(vzW);
vxW.vis(_Pt0, 1);
vyW.vis(_Pt0, 3);
vzW.vis(_Pt0, 150);


//Roof angle
double dRoofAngle = _ZW.angleTo(vzBm, -vyBm);

//Project point on beam axis
Line lnBmX(ptOrgBm, vxBm);
_Pt0 = lnBmX.intersect(Plane(_Pt0, vxW),0);

//Display
Display dp(-1);

//Draw symbol
dp.draw(PLine(_Pt0 + vxBm * dSymbolSize, _Pt0 - vxBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vyBm * dSymbolSize, _Pt0 - vyBm * dSymbolSize));
dp.draw(PLine(_Pt0 + vzBm * dSymbolSize, _Pt0 - vzBm * dSymbolSize));
dp.textHeight(.2*dSymbolSize);
dp.draw(scriptName(), _Pt0, vxBm, vyBm, 1.2, 2, _kDevice);

double dDepthCut = bm.dD(vzBm) - dVerticalRemainingHeight;

Point3d ptReference = _Pt0 + vxBm * dHorizontalLengthOfCut/cos(dRoofAngle) - vzW * (.5 * bm.dD(vzBm) - dDepthCut )/cos(dRoofAngle);
ptReference.vis();

// parhouse
double dLengthParHouse = U(5000);
double dHeightParHouse = U(400);
double dDepthParHouse = U(100);
ParHouse ph(ptReference, vxBm, vzW, vyBm, dLengthParHouse, dHeightParHouse, dDepthParHouse, -1, -1, 0);
ph.setRoundType(_kRound);
Body(ph.cuttingBody()).vis();
bm.addTool(ph);

// double cut
//Cut cut1(ptReference - vxBm * U(10), -vzBm);
//Cut cut2(ptReference - vzW * U(10), -vxW);
//
//DoubleCut doubleCut(cut1, cut2);
//bm.addToolStatic(doubleCut);

String sDescription = "Overhang with sharp cut";
sDescription.makeUpper();
Map itemMapFixing= Map();
 itemMapFixing.setString("DESCRIPTION", sDescription );
 itemMapFixing.setString("LENGTH", "");
 itemMapFixing.setString("WIDTH", "");
 itemMapFixing.setString("THICKNESS","");
 itemMapFixing.setString("DIAMETER","");
 itemMapFixing.setString("QUANTITY",1); 
 itemMapFixing.setString("MATERIAL","");
 itemMapFixing.setString("ARTICLENUMBER",sArticleNumber);
 ElemItem itemFixing(1, "OVERHANG", _Pt0, el.vecZ(), itemMapFixing);
 itemFixing.setShow(_kNo);
 el.addTool(itemFixing);


//Erase this tsl
//eraseInstance();











#End
#BeginThumbnail





#End
