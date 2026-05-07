#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
12.01.2009  -  version 1.0


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a brace (knee wall).
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// This tsl requires a roof element generated with a specific DSP detail. e.g. "Kreupelestijl1"
/// </remark>

/// History
/// Version 1.0   as@hsb-cad.com <mailto:as@hsb-cad.com>   12.01.2009
/// 


//Script uses mm
double dEps = U(.001,"mm");

//Beamcode of beam to replace with studs
String sBmCodeBrace = "KS1";
//Beamcode of beam to transform to a sheet
String sBmCodeSheet = "BP1";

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
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		//insertion point
		String strScriptName = "HZ-Brace"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Entity lstEntities[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element el = arSelectedElements[i];
			if( !el.bIsValid() ){
				continue;
			}
			lstEntities[0] = el;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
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

//Check if there is a valid element present
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Get selected element
Element el = (Element)_Entity[0];
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

//CoordSys
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

//Beams from element
Beam arBm[] = el.beam();

//Rafters
Beam arBmRafter[0];
int arNBmTypeRafter[] = {
	_kDakCenterJoist,
	_kDakLeftEdge,
	_kDakRightEdge
};
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( arNBmTypeRafter.find(bm.type()) != -1 ){
		arBmRafter.append(bm);
	}
}

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	Body bdBm = bm.realBody();
	//Beamcode
	String sBmCode = bm.name("beamCode").token(0);
	
	//CoordSys beam
	Vector3d vxBm = bm.vecX();
	if( vxBm.dotProduct(vxEl) < 0 ){
		vxBm = -vxBm;
	}
	Vector3d vzBm = bm.vecD(vzEl);
	Vector3d vyBm = vzBm.crossProduct(vxBm);	
	
	//Beam to replace with studs?
	if( sBmCode == sBmCodeBrace ){	
		//Extreme points of this beam
		//Beam X
		Line lnX(bm.ptCen(), vxBm);
		Point3d arPtBm[] = bdBm.allVertices();
		Point3d arPtBmX[] = lnX.orderPoints(arPtBm);
		if( arPtBmX.length() < 2 )continue;
		Point3d ptBmMin = arPtBmX[0];
		Point3d ptBmMax = arPtBmX[arPtBmX.length() - 1];
		//World Z
		Line lnZWorld(bm.ptCen(), _ZW);
		Point3d arPtBmZ[] = lnZWorld.orderPoints(arPtBm);
		if( arPtBmZ.length() < 2 )continue;
		Point3d ptBmBottom = arPtBmZ[0];
		Point3d ptBmTop = arPtBmZ[arPtBmZ.length() - 1];
	
		//Create studs
		for( int j=0;j<arBmRafter.length();j++ ){
			Beam bmRafter = arBmRafter[j];
			if( vxBm.dotProduct(bmRafter.ptCen() - ptBmMin) * vxBm.dotProduct(bmRafter.ptCen() - ptBmMax) > 0 )continue;
			
			//Create beam
			Beam bmStud;
			Point3d ptBottom = ptBmBottom + vxBm * vxBm.dotProduct(bmRafter.ptCen() - ptBmBottom);
			Point3d ptTop = ptBmTop + vxBm * vxBm.dotProduct(bmRafter.ptCen() - ptBmTop);
			double dBmLength = _ZW.dotProduct(ptTop - ptBottom);
			bmStud.dbCreate(bm.ptCen() + vxBm * vxBm.dotProduct(bmRafter.ptCen() - bm.ptCen()) - _ZW * .5 * bm.dD(_ZW), _ZW, -vxEl, _ZW.crossProduct(-vxEl), dBmLength, bmRafter.dD(vxEl), bm.dW(), 1, 0, 0);
			bmStud.setColor(32);
			bmStud.setType(_kStud);
			bmStud.setBeamCode("BRACE");
			bmStud.assignToElementGroup(el, TRUE, 0, 'Z');
			
			//Add beamcuts
			BeamCut bmCut1(ptTop, vxEl, vyEl, vzEl, U(1000), U(1000), U(1000), 0, 0, 1);
			BeamCut bmCut2(ptTop, vxEl, vyEl, vzEl, U(1000), U(1000), U(1000), 0, 1, 0);
			bmStud.addToolStatic(bmCut1);
			bmStud.addToolStatic(bmCut2);
		}

		//Delete this beam
		bm.dbErase();
	}
	else if( sBmCode == sBmCodeSheet ){//Beam to transform to sheet
		CoordSys csSh(bm.ptCen(), vxBm, vyBm, vzBm);
		double dShThickness = bm.dD(vzBm);
		PlaneProfile ppSh(csSh);
		ppSh = bdBm.shadowProfile(Plane(bm.ptCen(), vzBm));
		Sheet sh;
		sh.dbCreate(ppSh, dShThickness);
		sh.setColor(5);
		sh.assignToElementGroup(el, TRUE, -1, 'Z');
		
		//Delete this beam
		bm.dbErase();
	}
}

//Erase this tsl.
eraseInstance();

#End
#BeginThumbnail

#End
