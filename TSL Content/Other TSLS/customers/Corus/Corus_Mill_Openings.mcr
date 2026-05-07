#Version 7
#BeginDescription
cb 19sep05 v1.2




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
//TSL-cb_Mill_Openings
Unit (1,"mm");

String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strSide(0,arSSide,T("Side"));
int nSideRight= arNSide[arSSide.find(strSide,0)];

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(1,arSTurn,T("Turning direction"));
int nTurningDirectionWith= arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(2,arSOShoot,T("Overshoot"));
int nOverShoot= arNOShoot[arSOShoot.find(strOShoot,0)];


PropInt nToolingIndex(0,1,"Tooling Index");
//delta is the difference in milling size between layers
PropInt nDelt(1,5,"Gap between milling line on inner and outer sheet");

if (_bOnInsert){
	_Element.append(getElement("Select a  wall"));

	showDialogOnce();
	return;
}

int nDelta = nDelt;
if (_Element.length() == 0 ) {
	eraseInstance();
	return;
}

Element el = _Element[0];
_Pt0 = el.ptOrg();

CoordSys cs = el.coordSys();
Vector3d vX = cs.vecX();
Vector3d vY = cs.vecY();
Vector3d vZ = cs.vecZ();

Display disp(-1);

Sheet arSheet[] = el.sheet();

Opening arOpen[] = el.opening();
Display ds(-1);

//loop thru zones 1 & 2
int nZoneDepth;
int zn;
for (int iSheet = 1;iSheet<3;iSheet++){
	//loop thru all the openings
	nZoneDepth = nZoneDepth + el.zone(iSheet).dH();
	
	if( el.zone(iSheet).dH()>0 ){
		zn = iSheet;
	}
}

for (int iOpen=0;iOpen<arOpen.length();iOpen++){
	Opening tmpOpen = arOpen[iOpen];

	//need a polyline for the mill element
	PLine plMill = tmpOpen.plShape();
	Body bdMill(plMill,vZ*U(10),0); 

	Point3d ptBL = bdMill.ptCen() - vX/2 * tmpOpen.width() - vY/2 * tmpOpen.height(); 
	Point3d ptBR = bdMill.ptCen() + vX/2 * tmpOpen.width() - vY/2 * tmpOpen.height(); 
	Point3d ptTL = bdMill.ptCen() - vX/2 * tmpOpen.width() + vY/2 * tmpOpen.height(); 
	Point3d ptTR = bdMill.ptCen() + vX/2 * tmpOpen.width() + vY/2 * tmpOpen.height(); 

	//iLayer = 0 or 1, 0 for inner sheet 1 for outersheet
	int iLayer = zn-1;
//if ptBL is LOWER than bmBottom.ptCen(), then assume this is a door
	int iPresumeDoor = 0;
	Beam arBeam[] = el.beam();
	Beam arBeamPar[] = vY.filterBeamsPerpendicularSort(arBeam);
	Beam bmBottom = arBeamPar[0];
	Body bd1 = bmBottom.realBody();
	bd1.vis();
	bmBottom.ptCen().vis(2);
	ptBL.vis(2);
	if (vY.dotProduct(bmBottom.ptCen() - ptBL) > 0) {
		iPresumeDoor = 1;	
	}
	
	if ((_kWindow == tmpOpen.openingType()) || (0 == iPresumeDoor)){
		ptBL = ptBL + vX*nDelta*iLayer + vY*nDelta*iLayer;
		ptBR = ptBR - vX*nDelta*iLayer + vY*nDelta*iLayer;
		ptTL = ptTL + vX*nDelta*iLayer - vY*nDelta*iLayer;
		ptTR = ptTR - vX*nDelta*iLayer - vY*nDelta*iLayer;
		Point3d ptMidTop = ptTL + Vector3d(ptTR - ptTL)/2;//vX*ptTL.dotProduct(ptTR)/2;
		Point3d ptMidBottom = ptBL + Vector3d(ptBR - ptBL)/2;//+ vX*ptBL.dotProduct(ptBR)/2;
		Point3d ptMidLeft = ptBL + Vector3d(ptTL - ptBL)/2;//+ vY*ptBL.dotProduct(ptTL)/2;
		Point3d ptMidRight = ptBR + Vector3d(ptTR - ptBR)/2;//+ vY*ptBR.dotProduct(ptTR)/2;

		PLine pl1(ptMidLeft - vY*15, ptBL, ptMidBottom - vX*15);
		PLine pl2(ptMidBottom + vX*15, ptBR, ptMidRight - vY*15);
		PLine pl3(ptMidRight + vY*15, ptTR, ptMidTop + vX*15);
		PLine pl4(ptMidTop - vX*15, ptTL, ptMidLeft + vY*15);

		ElemMill emMill1(zn,pl1,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		ElemMill emMill2(zn,pl2,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		ElemMill emMill3(zn,pl3,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		ElemMill emMill4(zn,pl4,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
//		ds.draw(emMill,iSheet);
 		_Element0.addTool(emMill1);
 		_Element0.addTool(emMill2);
 		_Element0.addTool(emMill3);
 		_Element0.addTool(emMill4);
	}
	else if ((_kDoor == tmpOpen.openingType()) || (1 == iPresumeDoor)){
		ptBL = ptBL + vX*nDelta*iLayer ;
		ptBR = ptBR - vX*nDelta*iLayer ;
		ptTL = ptTL + vX*nDelta*iLayer - vY*nDelta*iLayer;
		ptTR = ptTR - vX*nDelta*iLayer - vY*nDelta*iLayer;
		Point3d ptMidTop = ptTL + Vector3d(ptTR - ptTL)/2;
		Point3d ptMidBottom = ptBL + Vector3d(ptBR - ptBL)/2;
		Point3d pt1ThirdLeft = ptBL + Vector3d(ptTL - ptBL)/3;
		Point3d pt2ThirdLeft = ptBL + Vector3d(ptTL - ptBL)/3*2;
		Point3d pt1ThirdRight = ptBR + Vector3d(ptTR - ptBR)/3;
		Point3d pt2ThirdRight = ptBR + Vector3d(ptTR - ptBR)/3*2;

		PLine pl1(pt1ThirdLeft - vY*15, ptBL);
		PLine pl2(ptBR, pt1ThirdRight - vY*15);
		PLine pl3( pt1ThirdRight + vY*15, pt2ThirdRight - vY*15);
		PLine pl4(pt2ThirdRight + vY*15, ptTR, ptMidTop + vX*15);
		PLine pl5(ptMidTop - vX*15, ptTL, pt2ThirdLeft + vY*15);
		PLine pl6(pt2ThirdLeft - vY*15, pt1ThirdLeft + vY*15);

		ElemMill emMill4(zn,pl4,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		ElemMill emMill5(zn,pl5,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		if (_kLeft == nSideRight){
			nSideRight = _kRight;
		}
		else{
			nSideRight = _kLeft;
		}
		ElemMill emMill1(zn,pl1,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		ElemMill emMill2(zn,pl2,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		ElemMill emMill3(zn,pl3,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		ElemMill emMill6(zn,pl6,nZoneDepth,nToolingIndex, nSideRight ,nTurningDirectionWith,nOverShoot);
		if (_kLeft == nSideRight){
			nSideRight = _kRight;
		}
		else{
			nSideRight = _kLeft;
		}			
//		ds.draw(emMill,iSheet);
 		_Element0.addTool(emMill1);
 		_Element0.addTool(emMill2);
 		_Element0.addTool(emMill3);
 		_Element0.addTool(emMill4);
 		_Element0.addTool(emMill5);
 		_Element0.addTool(emMill6);
	}


  // add the script entity to the element group itself
	assignToElementGroup(_Element0,TRUE,0,'E');
}





#End
#BeginThumbnail





#End
