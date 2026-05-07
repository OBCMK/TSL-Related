#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
24.04.2009  -  version 1.0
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
/// This tsl changes the outline of an opening
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// Opening Description must be in the following format: "L;2;200;R;4;100"
/// This means the the 2 beams at the top left of the opening are extended with a step of 200 
/// and that the 4 beams at the top right of the opening are extended with a step of 400
///
/// Only applied when wall regerenates
/// </remark>

/// <version  value="1.04" date="24.04.2009"></version>

/// <history>
/// AS - 1.00 - 24.04.2009 - Pilot version
/// </history>

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	//Select a set of log elements
	PrEntity ssE(T("|Select one, or more, log walls|"), ElementLog());
	
	if( ssE.go() ){
		Entity arEntLog[] = ssE.set();
		
		String strScriptName = "JBL-IndentOpening"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		//Store the properties to the catalog
		setCatalogFromPropValues("MasterToSatellite");

		for( int i=0;i<arEntLog.length();i++ ){
			ElementLog el = (ElementLog)arEntLog[i];
			lstElements[0] = el;
	
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mapTsl);
		}
	}
		
	eraseInstance();
	return;
}

//Set the properties from the master to this satellite
if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

//Is there an element selected?
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Selected element
Element el = _Element[0];

//Assign to tooling layer
assignToElementGroup(el, TRUE, 0, 'T');

//Coordsys
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

Vector3d vyElNegative = -vyEl;

Beam arBm[] = el.beam();

if( TRUE || _bOnElementConstructed ){
	//Opening
	Opening arOp[] = el.opening();
	for( int i=0;i<arOp.length();i++ ){
		//Opening
		OpeningLog op = (OpeningLog)arOp[i];
		
		//Shape
		PLine plOp = op.plShape();
		
		//Description
		String sOpDescr = op.description(); //e.g. L;2;200;R;4;150
		
		//Indent left
		int nNrOfBeamsLeft = sOpDescr.token(1).atoi();
		double dStepLeft = sOpDescr.token(2).atof();
		
		//Indent right
		int nNrOfBeamsRight = sOpDescr.token(4).atoi();
		double dStepRight = sOpDescr.token(5).atof();
		
		//Left
		Beam arBmLeft[0];
		if( nNrOfBeamsLeft > 0 && dStepLeft > 0 ){
			PLine plTmp = plOp;
			plTmp.transformBy(-vxEl * U(10));
			PlaneProfile ppTmp(csEl);
			ppTmp.joinRing(plTmp, _kAdd);
			
			for( int j=0;j<arBm.length();j++ ){
				Beam bm = arBm[j];
				Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
				Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
				if( ppTmp.pointInProfile(ptBmMin) == _kPointInProfile || ppTmp.pointInProfile(ptBmMax) == _kPointInProfile )
					arBmLeft.append(bm);
			}
		}
		//Order beams
		arBmLeft = (-vyEl).filterBeamsPerpendicularSort(arBmLeft);
	
		for( int j=0;j<nNrOfBeamsLeft && j<arBmLeft.length();j++ ){
			Beam bm = arBmLeft[j];
			
			//Stretch beam
			Vector3d vTool = bm.vecX();
			Point3d ptTool = bm.ptRef() + bm.vecX() * bm.dLMax();
			if( vTool.dotProduct(vxEl) < 0 ){
				vTool *= -1;
				ptTool = bm.ptRef() + bm.vecX() * bm.dLMin();
			}
			ptTool += vTool * (nNrOfBeamsLeft - j) * dStepLeft;
			Cut cut(ptTool, vTool);
			ptTool.vis(5);
			bm.addTool(cut, _kStretchOnToolChange);		
		}
		
		//Right
		Beam arBmRight[0];
		if( nNrOfBeamsRight > 0 && dStepRight > 0 ){
			PLine plTmp = plOp;
			plTmp.transformBy(vxEl * U(10));
			PlaneProfile ppTmp(csEl);
			ppTmp.joinRing(plTmp, _kAdd);
			
			for( int j=0;j<arBm.length();j++ ){
				Beam bm = arBm[j];
				Point3d ptBmMin = bm.ptRef() + bm.vecX() * bm.dLMin();
				Point3d ptBmMax = bm.ptRef() + bm.vecX() * bm.dLMax();
				if( ppTmp.pointInProfile(ptBmMin) == _kPointInProfile || ppTmp.pointInProfile(ptBmMax) == _kPointInProfile )
					arBmRight.append(bm);
			}		
		}
		//Order beams
		arBmRight = (-vyEl).filterBeamsPerpendicularSort(arBmRight);
	
		for( int j=0;j<nNrOfBeamsRight && j<arBmRight.length();j++ ){
			Beam bm = arBmRight[j];
			
			//Stretch beam
			Vector3d vTool = -bm.vecX();
			Point3d ptTool = bm.ptRef() + bm.vecX() * bm.dLMin();
			if( vTool.dotProduct(vxEl) > 0 ){
				vTool *= -1;
				ptTool = bm.ptRef() + bm.vecX() * bm.dLMax();
			}
			ptTool += vTool * (nNrOfBeamsRight - j) * dStepRight;
			Cut cut(ptTool, vTool);
			
			bm.addTool(cut, _kStretchOnToolChange);		
		}
	}
}




#End
#BeginThumbnail

#End
