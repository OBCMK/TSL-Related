#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.02.2009  -  version 1.9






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
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 03.12.2008
* version 1.0: 	Pilot version
* date: 08.12.2008
* version 1.1: 	Create blocking pieces
* date: 11.12.2008
* version 1.2: 	Add different types of slabs
*				Store state in dwg
* date: 15.12.2008
* version 1.3: 	Position blocking based on realbody of beam
*				Find T-Connections in the old fashioned way
* version 1.4: 	Option to add blocking to end of T-Beam
*				Add minimum distance for blocking to edge
* version 1.5: 	Add color for beams
* date: 24.12.2008
* version 1.6: 	Beamcode-filter implemented as property
* date: 10.02.2009
* version 1.7: 	Bug on propString index
* date: 11.02.2009
* version 1.8: 	Bug on filter on beamcodes solved
*				No double tsls attached to an element
* date: 17.02.2009
* version 1.9: 	T Beam must (almost) contact the blocking beam
*
*/

//Side of blocking
String arSSide[] = {
	T("|Left|"),
	T("|Right|"),
	T("|Left & Right|"),
	T("|Top|"),
	T("|Bottom|"),
	T("|Top & Bottom|")
};
PropString sSide(0, arSSide, T("|Side of blocking|"));

//Dimensions of blocking
PropDouble dHeightBlocking(0, U(206), T("|Height of blocking|"));
PropDouble dWidthBlocking(1, U(70), T("|Width of blocking|"));
PropDouble dLengthBlocking(2, U(192), T("|Length of blocking|"));

//BeamCode of beam for t-connection for blocking
PropString sBmCodeToEndBlocking(1, "", T("|Beamcode to end blocking|"));

//Attache blocking to
String arSAttachBlockingTo[0];
arSAttachBlockingTo.append(T("|B4 slabs|"));
arSAttachBlockingTo.append(T("|Normal slabs|"));
//Extend this list
PropString sAttachBlockingTo(2, arSAttachBlockingTo, T("|Attach blocking to|"));
//beam types to attache blocking to		index of sAttachBlockingTo in arSAttachBlockingTo
int arNBmType[0];							int arNBmTypeIndex[0];
arNBmType.append(_kDakCenterJoist);		arNBmTypeIndex.append(0);
arNBmType.append(_kDakLeftEdge);		arNBmTypeIndex.append(0);
arNBmType.append(_kDakRightEdge);		arNBmTypeIndex.append(0);
arNBmType.append(_kDakCenterJoist);		arNBmTypeIndex.append(1);
arNBmType.append(_kDakLeftEdge);		arNBmTypeIndex.append(1);
arNBmType.append(_kDakRightEdge);		arNBmTypeIndex.append(1);

//Extend this list
//beam codes to attache blocking to		index of sAttachBlockingTo in arSAttachBlockingTo
String arSBmCode[0];							int arNBmCodeIndex[0];
arSBmCode.append("BBS1");					arNBmCodeIndex.append(1);

//Extend this list

PropString sBmCodeBlocking(3, "BLOCKING", T("|Beamcode for blocking pieces|"));

// filter beams with beamcode
PropString sFilterBC(4,"BFS1;BRS1;BBS2",T("|Filter beams with beamcode|"));

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sBlockingAtEndOfTBeam(5, arSYesNo, T("|Blocking at the end of the T-Beam|"),1);

String arSBlockingAtEdge[] = {
	T("|Never allow blocking closer than specified distance from the edge|"),
	T("|Outside blocing closer than the specified distance is not allowed|")
};
PropString sBlockingAtEdge(6, arSBlockingAtEdge, T("|Blocking at edge|"));

PropDouble dMinimumDistanceFromEdge(3, U(300), T("|Minimum distance from the edge|"));

PropInt nBmColor(0, 32, T("|Beam color|"));

//String arSYesNo[] = {T("|Yes|"), T("|No|")};
//int arNYesNo[] = {_kYes, _kNo};
//PropString sDoubleBlockingAtElementEdgeAllowed(4, arSYesNo, T("|Double blocking at element edge allowed|"), 1);

//PropDouble dMinimalDistanceToEdge(3, U(250), T("|Minimal distance to blocking at edge|"));

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialogOnce();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		String strScriptName = "Myr-BlockingSlabs"; // name of the script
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
		setCatalogFromPropValues("MasterToSatellite");
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element selectedEl = arSelectedElements[i];
			
			lstElements[0] = selectedEl;
			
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

//Number of elements
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
int nSide = arSSide.find(sSide);
int nIndexAttacheBlockingTo = arSAttachBlockingTo.find(sAttachBlockingTo);
int nBlockingAtEdge = arSBlockingAtEdge.find(sBlockingAtEdge,0);
int nBlockingAtTheEndOfTBeam = arNYesNo[arSYesNo.find(sBlockingAtEndOfTBeam, 1)];
//int nDoubleBlockingAtElementAdgeAllowed = arNYesNo.find(nDoubleBlockingAtElementAdgeAllowed, 1);
String sFBC = sFilterBC + ";";
String arSFilterBeamCode[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
	String sTokenBC = sFBC.token(nIndexBC);
	nIndexBC++;
	if(sTokenBC.length()==0){
		sIndexBC++;
		continue;
	}
	sIndexBC = sFBC.find(sTokenBC,0);

	arSFilterBeamCode.append(sTokenBC);
}


//Map top local variables.. might change based on side/location of blocking
double dHBlock = dHeightBlocking;
double dWBlock = dWidthBlocking;
double dLBlock = dLengthBlocking;

//Selected element
Element el = _Element[0];
_Pt0 = el.ptOrg();
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//eraseExisting blocking tsls
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == _ThisInst.scriptName() )
		tsl.dbErase();
}

//Assign to element
assignToElementGroup(el);

//PlaneProfile of zone 0
PlaneProfile ppZn0 = el.profBrutto(0);

int arNBmTypeToAttachBlocking[0];
for( int i=0;i<arNBmType.length();i++ ){
	if( arNBmTypeIndex[i] == nIndexAttacheBlockingTo ){
		arNBmTypeToAttachBlocking.append(arNBmType[i]);
	}
}

String arSBmCodeToAttachBlocking[0];
for( int i=0;i<arSBmCode.length();i++ ){
	if( arNBmCodeIndex[i] == nIndexAttacheBlockingTo ){
		arSBmCodeToAttachBlocking.append(arSBmCode[i]);
	}
}

//Find beams which are used for the blocking
Beam arBm[] = el.beam();
Beam arBmBlocking[0];
Beam arBmT[0];
Beam arBmAlreadyExistingBlocking[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	String sBmCode = bm.name("beamCode").token(0);
	int nBmType = bm.type();
	
	if( (arSBmCodeToAttachBlocking.find(sBmCode) != -1) || 	(arNBmTypeToAttachBlocking.find(nBmType) != -1) ){
		if( arSFilterBeamCode.find(sBmCode) == -1 ){
			arBmBlocking.append(bm);
		}
	}
	
	if( sBmCode != "" && sBmCode == sBmCodeToEndBlocking ){
		arBmT.append(bm);
	}
	
	if( sBmCode == sBmCodeBlocking ){
		arBmAlreadyExistingBlocking.append(bm);
	}
}

for( int i=0;i<arBmBlocking.length();i++ ){
	Beam bmBlocking = arBmBlocking[i];
	Body bdBmBlocking = bmBlocking.realBody();
	bdBmBlocking.vis(bmBlocking.color());
	
	//CoordSys
	CoordSys csBm = bmBlocking.coordSys();
	Vector3d vxBm = bmBlocking.vecX();
	Vector3d vyBm = bmBlocking.vecY();
	Vector3d vzBm = bmBlocking.vecZ();
	//Center point
	Point3d ptBm = bmBlocking.ptCen();
	//Extremes
	Point3d ptBmMin = bmBlocking.ptRef() + bmBlocking.vecX() * bmBlocking.dLMin();
	Point3d ptBmMax = bmBlocking.ptRef() + bmBlocking.vecX() * bmBlocking.dLMax();
	//Line
	Line lnBm(ptBm, vxBm);
	
	//Vectors used to find the positions to create blocking pieces
	Vector3d arVSide[0];
	Vector3d vLeftRight = bmBlocking.vecD((-vxEl - vyEl));
	Vector3d vTopBottom = bmBlocking.vecD(vzEl);
	vLeftRight.vis(ptBm, 3);
	vTopBottom.vis(ptBm, 150);
	if( nSide == 0 || nSide == 2 ){//"Left" or "Left & Right"
		arVSide.append(vLeftRight);
	}
	if( nSide == 1 || nSide == 2 ){//"Right" or "Left & Right"
		arVSide.append(-vLeftRight);
	}
	if( nSide == 3 || nSide == 5 ){//"Top" or "Top & Bottom"
		arVSide.append(vTopBottom);
		dWBlock = dHeightBlocking;
		dHBlock = dWidthBlocking;
	}
	if( nSide == 4 || nSide == 5 ){//"Bottom" or "Top & Bottom"
		arVSide.append(-vTopBottom);
		dWBlock = dHeightBlocking;
		dHBlock = dWidthBlocking;
	}
	
	Vector3d arVBmX[] = {-vxBm, vxBm};
	for( int j=0;j<arVBmX.length();j++ ){
		Vector3d vBmX = arVBmX[j];
		Line lnT(ptBm, vBmX);
		
		double dTMin;
		Beam bmTMin;
		int bPtMinSet = FALSE;
		for( int k=0;k<arBmT.length();k++ ){
			Beam bmT = arBmT[k];
			Point3d ptIntersect = lnT.intersect(Plane(bmT.ptCen(), _ZW.crossProduct(bmT.vecX())),0);
			
			Point3d ptBmTMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
			Point3d ptBmTMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
			if( (bmT.vecX().dotProduct(ptBmTMin - ptIntersect) * bmT.vecX().dotProduct(ptBmTMax - ptIntersect)) > 0 )continue;
			
			if( abs(vxBm.dotProduct(ptBmMin - ptIntersect)) > bmBlocking.dD(vyBm) && abs(vxBm.dotProduct(ptBmMax - ptIntersect)) > bmBlocking.dD(vyBm) )continue;
			
			double dDist = vBmX.dotProduct(ptIntersect - ptBm);
			if( dDist<0 )continue;
			
			if( !bPtMinSet ){
				bmTMin = bmT;
				dTMin = dDist;
				bPtMinSet = TRUE;
			}
			else{
				if( dDist < dTMin ){
					bmTMin = bmT;
					dTMin = dDist;
				}
			}
		}
		
		if( bPtMinSet ){
			Beam bmT = bmTMin;
			Point3d ptBmTMin = bmT.ptRef() + bmT.vecX() * bmT.dLMin();
			Point3d ptBmTMax = bmT.ptRef() + bmT.vecX() * bmT.dLMax();
			if( nBlockingAtTheEndOfTBeam ){
				Point3d arPtBlockingAtEndOfTBm[] = {
					ptBmTMin + bmT.vecX() * .5 * dWidthBlocking - vBmX * .5 * (bmT.dD(vBmX) + dLengthBlocking),
					ptBmTMax - bmT.vecX() * .5 * dWidthBlocking - vBmX * .5 * (bmT.dD(vBmX) + dLengthBlocking)
				};
				
				for( int k=0;k<arPtBlockingAtEndOfTBm.length();k++ ){
					Point3d pt = arPtBlockingAtEndOfTBm[k];
					Beam bm;
					bm.dbCreate(pt, vBmX, bmT.vecX(), vBmX.crossProduct(bmT.vecX()), dLengthBlocking, dWidthBlocking, dHeightBlocking, 0, 0, 0);
					bm.setColor(nBmColor);
					bm.setBeamCode(sBmCodeBlocking);
					bm.assignToElementGroup(el, TRUE, 0, 'Z');
					
					//Remove already existing blocking if it has overlap with this one.
					for( int l=0;l<arBm.length();l++ ){
						Beam bmAlReadyExistingBm = arBm[l];
						if( bmAlReadyExistingBm.realBody().hasIntersection(bm.envelopeBody()) ){
							bm.dbErase();
						}
					}
					//Add the new blocking to the list of already existing blocking
					arBmAlreadyExistingBlocking.append(bm);
					arBm.append(bm);
				}
			}
			
			
			Point3d ptNewBm = lnBm.intersect(Plane(bmT.ptCen(), vBmX), -.5 * (bmT.dD(vBmX) + dLengthBlocking));
			ptNewBm.vis();
			
			LineSeg lnSegMinMax = ppZn0.extentInDir(bmT.vecX());
			lnSegMinMax.vis(j);
			Point3d ptEdgeLeft = lnSegMinMax.ptStart();
			Point3d ptEdgeRight = lnSegMinMax.ptEnd();
			
			for( int k=0;k<arVSide.length();k++ ){
				Vector3d vSide = arVSide[k];
				
				Point3d arPtBm[] = bdBmBlocking.intersectPoints(Line(ptNewBm, vSide));
				if( arPtBm.length() == 0 )continue;
				
				Point3d ptBm = arPtBm[arPtBm.length() - 1];
				ptBm.vis(j);
				
				//Ignore blocking at the edge
				if( dMinimumDistanceFromEdge > 0 ){
					if( abs(bmT.vecX().dotProduct(ptBm - ptEdgeLeft)) < dMinimumDistanceFromEdge ){
						if( nBlockingAtEdge == 0 ){//never blocking at the side within the specified distance
							continue;
						}
						else if( nBlockingAtEdge == 1 ){//no blocking outside beam within the specified distance
							if( (nSide == 0 || nSide == 2) && k == 0 ){//"Left" or "Left & Right"
								continue;
							}							
						}
					}
					else if( abs(bmT.vecX().dotProduct(ptBm - ptEdgeRight)) < dMinimumDistanceFromEdge ){
						if( nBlockingAtEdge == 0 ){//never blocking at the side within the specified distance
							continue;
						}
						else if( nBlockingAtEdge == 1 ){//no blocking outside beam within the specified distance
							if( (nSide == 1 || nSide == 2) && k == (arVSide.length() - 1) ){//"Right" or "Left & Right"
								continue;
							}							
						}
					}
					
				}

				Body bdBm(ptBm, vBmX, vSide, vBmX.crossProduct(vSide), dLBlock, dWBlock, dHBlock, 0, 1, 0);
				bdBm.vis(j);
				Beam bm;
				bm.dbCreate(ptBm, -vBmX, vSide, -vBmX.crossProduct(vSide), dLBlock, dWBlock, dHBlock, 0, 1, 0);
				bm.setColor(nBmColor);
				bm.setBeamCode(sBmCodeBlocking);
				bm.assignToElementGroup(el, TRUE, 0, 'Z');
				
				//Remove already existing blocking if it has overlap with this one.
				for( int l=0;l<arBm.length();l++ ){
					Beam bmAlReadyExistingBlock = arBm[l];
					if( bmAlReadyExistingBlock.realBody().hasIntersection(bm.envelopeBody()) ){
						bm.dbErase();
					}
				}
				//Add the new blocking to the list of already existing blocking
				if( bm.bIsValid() )
					arBmAlreadyExistingBlocking.append(bm);
			}
		}
	}
}

//eraseInstance();


















#End
#BeginThumbnail







#End
