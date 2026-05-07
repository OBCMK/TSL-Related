#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
10.03.2009  -  version 1.0






#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl places an angled iron at the t-connection of the two selected beams
/// </summary>

/// <insert>
/// Select two beams
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="10.03.2009"></version>

/// <history>
/// AS - 1.00 - 10.03.2009 	- Pilot version
/// </history>

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Sizes
//Lengths
PropDouble dMPLength1(0, U(100), T("|Length 1|"));
PropDouble dMPLength2(1, U(100), T("|Length 2|"));
//Width
PropDouble dMPWidth(2, U(50), T("|Width|"));
//Thickness
PropDouble dMPThickness(3, U(8), T("|Thickness|"));
//Position rod
PropDouble dXRod(4, U(50), T("|Position rod|"));
//Diameter rod
PropDouble dDiamRod(5, U(10), T("|Diameter rod|"));

//Article number
PropString sArticleNumber(0, "", T("|Articlenumber|"));

//Side
String arSYesNo[] = {T("|Yes|"),T("|No|")};
int arNSide[] = {-1, 1};
PropString sSwapSide(0, arSYesNo, T("|Flip side|"),1);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("|Select first beam(s)|"), Beam());
	if( ssE.go() ){
		Beam arBmMale[] = ssE.beamSet();
		Beam bmFemale = getBeam(T("|Select second beam|"));
		
		String strScriptName = "LP-AngleIron"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[2];
		
		lstBeams[1] = bmFemale;
		Element lstElements[0];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arBmMale.length();i++ ){
			Beam bmMale = arBmMale[i];
			
			lstBeams[0] = bmMale;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}
int nSide = arNSide[arSYesNo.find(sSwapSide,1)];

//Display
Display dp(-1);

//Beams
Beam bm0 = _Beam0;
Beam bm1 = _Beam1;

//Element
Element el = bm0.element();

//CoordSys element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//CoordSys
Vector3d vxMP = _Z1;
Vector3d vzMP = _Y1;
if( vzEl.dotProduct(vzMP) < 0 )
	vzMP = -vzMP;
Vector3d vyMP = vzMP.crossProduct(vxMP) * nSide;

//Insertion point of metalpart
Point3d ptMP = _Pt0 + vyMP * .5 * bm0.dD(vyMP) + vzMP * U(100);

//Metalpart
Body bd1(ptMP, vxMP, vyMP, vzMP, dMPLength1, dMPThickness, dMPWidth, -1, 1, 0);
Body bd2(ptMP, vyMP, -vxMP, vzMP, dMPLength1, dMPThickness, dMPWidth, 1, 1, 0);
Point3d ptRod1 = ptMP - vxMP * dXRod + vyMP * .5 * dMPThickness;
Point3d ptRod2 = ptMP + vyMP * dXRod - vxMP * .5 * dMPThickness;
Body bdRod(ptRod1, ptRod2, .5 * dDiamRod);

//Draw metalpart
Body bdMP = bd1;
bdMP.addPart(bd2);
bdMP.addPart(bdRod);
dp.draw(bdMP);

//Export as elemItem
if( el.bIsValid() ){
	//Assign to element
	assignToElementGroup(el, TRUE, 0, 'T');
	
	Map itemMap= Map();
	 itemMap.setString("DESCRIPTION", "Angle Iron");
	 itemMap.setString("LENGTH", "");
	 itemMap.setString("WIDTH", "");
	 itemMap.setString("THICKNESS","");
	 itemMap.setString("DIAMETER","");
	 itemMap.setString("QUANTITY",1); 
	 itemMap.setString("MATERIAL","");
	 itemMap.setString("ARTICLENUMBER",sArticleNumber);
	 ElemItem item(1, "AngleIron", _Pt0, el.vecZ(), itemMap);
	 item.setShow(_kNo);
	 el.addTool(item);
}

#End
#BeginThumbnail

#End
