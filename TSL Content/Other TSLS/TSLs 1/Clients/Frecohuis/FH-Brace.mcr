#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
04.02.2010  -  version 1.2





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a brace (knee wall) whit sheeting attached to each stud.
/// </summary>

/// <insert>
/// Select a set of elements. The tsl is reinserted for each element
/// </insert>

/// <remark Lang=en>
/// This tsl requires a roof element generated with a specific DSP detail. e.g. "Kreupelestijl 1"
/// </remark>

/// <version  value="1.01" date="19.10.2009"></version>

/// <history>
/// AS - 1.00 - 08.10.2009 -	Pilot version
/// AS - 1.01 - 19.10.2009 -	Change zone of sheeting next to studs
/// AS - 1.02 - 04.02.2010 -	Check if bm.dD(vzBm) is the thickness or bm.dD(vyBm)
/// </history>

//Script uses mm
double dEps = U(.001,"mm");

//Beamcode of beam to replace with studs
String sBmCodeBrace = "KS1";
//Beamcode of beam to transform to a sheet
String sBmCodeSheet = "BP1";

PropDouble dThicknessSheet(0, U(11), T("|Thickness sheet|"));
PropDouble dShrink(1, U(10), T("|Shrink sheet|"));

PropInt nColorSheet(0, 2, T("|Color sheet|"));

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
		String strScriptName = "FH-Brace"; // name of the script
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
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = ptEl;

// create plane
Plane pnZElement(ptEl, vzEl);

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
			
			// coordsys of new stud
			CoordSys csStud = bmStud.coordSys();
			Point3d ptStud = csStud.ptOrg();
			Vector3d vxStud = csStud.vecX();
			Vector3d vyStud = csStud.vecY();
			Vector3d vzStud = csStud.vecZ();
			
			// create sheeting on both sides of stud
			Point3d ptRefSheet = bmStud.ptCen() + vxStud * vxStud.dotProduct(ptBottom - bmStud.ptCen()) - vzStud * .5 * bmStud.dH();
			ptRefSheet.vis();
			
			// create two lines to find the other corner points
			Line lnZWorld(ptRefSheet, _ZW);
			Line lnZElement(ptRefSheet, vzEl);
			Point3d ptSheetTop = lnZWorld.intersect(pnZElement,0);
			Point3d ptSheetFront = lnZElement.intersect(pnZElement,0);
			
			// create pline
			PLine plSheet(vxEl);
			plSheet.addVertex(ptRefSheet);
			plSheet.addVertex(ptSheetTop);
			plSheet.addVertex(ptSheetFront);
			plSheet.close();
			plSheet.vis(1);
//			return;
			
			// create sheeting on both sides of the stud
			CoordSys csSheet(ptStud, -vzEl, vyEl, vxEl);
			PlaneProfile ppSheet(csSheet);
			ppSheet.joinRing(plSheet, _kAdd);
			ppSheet.shrink(dShrink);
			ppSheet.vis(5);
			
			// create 2 sheets
			for( int i=-1;i<2;i+=2 ){
				PlaneProfile ppThisSheet = ppSheet;
				ppThisSheet.transformBy(vxEl * i * .5 * bmStud.dW());
				ppThisSheet.vis(4);
				
				Sheet sh;
				sh.dbCreate(ppThisSheet, dThicknessSheet, i);
				sh.setColor(nColorSheet);
				sh.assignToElementGroup(el, TRUE, -3, 'Z');
			}
			
			//Add beamcuts
			Cut cut(ptTop, vzEl);
			bmStud.addToolStatic(cut, _kStretchOnInsert);
		}

		//Delete this beam
		bm.dbErase();
	}
	else if( sBmCode == sBmCodeSheet ){//Beam to transform to sheet
		CoordSys csSh(bm.ptCen(), vxBm, vyBm, vzBm);
		double dShThickness = bm.dD(vzBm);
		Vector3d vPlane = vzBm;
		if( bm.dD(vyBm) < dShThickness ){
			dShThickness = bm.dD(vyBm);
			vPlane = vyBm;
		}
		PlaneProfile ppSh(csSh);
		ppSh = bdBm.shadowProfile(Plane(bm.ptCen(), vPlane));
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
