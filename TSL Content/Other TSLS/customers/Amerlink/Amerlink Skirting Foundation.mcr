#Version 7
#BeginDescription
Adds skirting to foundation of logwalls

v1.0: 12-Jan-2007: David Rueda (dr@hsb-cad.com)
*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2006 by
 hsbSOFT N.V.
 ECUADOR

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
U(25, 1);
PropDouble dVOff(0,0,T("Vertical offset from wall"));
PropDouble dZOff(1,U(38.1,1.5),T("Skirting depth"));
PropDouble dLOff(2,U(203.2,8),T("Left offset (from wall end)")); 
PropDouble dROff(3,U(203.2,8),T("Right offset (from wall end)")); 
PropString sExPr(0, ExtrProfile().getAllEntryNames(), T("Extrusion profile name"));
PropDouble dLAngle(4,45,T("Left cut angle"));dLAngle.setFormat(_kAngle);
PropDouble dRAngle(5,45,T("Rigth cut angle"));dRAngle.setFormat(_kAngle);

setMarbleDiameter(U(.6));
if (_bOnInsert){
	
	showDialogOnce();
	Entity ent=getElement(T("Select element"));

	if (!ent.bIsKindOf(ElementLog())){
		reportError("\n"+T("No valid element logWall selected"));
		return;
	}
	_Element.append((Element)ent);

	Element el=(Element)ent;
	CoordSys csEl=el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	_Pt0=csEl.ptOrg();

	//Creating skirting beams
	Beam bmSkirting1,bmSkirting2;
	
	bmSkirting1.dbCreate(_Pt0,vx,vz,vy);
	bmSkirting1.setColor(32);
	_Map.setEntity("bmSkirting1",bmSkirting1);

	bmSkirting2.dbCreate(_Pt0,vx,vz,vy);
	bmSkirting1.setColor(32);
	_Map.setEntity("bmSkirting2",bmSkirting2);

	return;
}

if(_bOnElementConstructed){
	reportWarning("\n"+T("tsl Amerlink Skirting Foundation will be erased, please insert it again"));
	eraseInstance();
	return;

}//End of _bOnElementConstructed

_ThisInst.assignToElementGroup(_Element0);
setDependencyOnEntity(_Element0);


if(_Element.length()==0){
	reportMessage("\n"+T("No element selected"));
	return;
}

ElementLog elLog=(ElementLog) _Element0;
if (!elLog.bIsValid()){
	reportError("\n"+T("No valid element logWall selected"));
	return;
}

CoordSys csEl=elLog.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();
_Pt0=csEl.ptOrg();

//Get length of wall
Wall wl=(Wall)_Element0;
double dWallLength=abs(vx.dotProduct(wl.ptStart()-wl.ptEnd()));

Point3d ptLeftEnd=elLog.ptOrg();
Point3d ptRightEnd=elLog.ptOrg()+vx*dWallLength;

//Realigning ptLeftEnd and ptRightEnd to el.ptOrg() along el.vecZ() (Just to make it for sure)
ptLeftEnd+=vz*vz.dotProduct(_Pt0-ptLeftEnd);
ptRightEnd+=vz*vz.dotProduct(_Pt0-ptRightEnd);
//ptRightEnd.vis();ptLeftEnd.vis();

Point3d ptIns=_Pt0;
		
//Vertical realign
ptIns+=vy*-dVOff;

//Horizontal realign
//Align to ptLeftEnd
ptIns+=vx*vx.dotProduct(ptLeftEnd-ptIns);
//Adding left offset
ptIns+=vx*dLOff;

//Depth realign
ptIns+=vz*-dZOff;

//Creating cuts for mitre connection. WARNING: Right cut must be applied first
//Right cut
Point3d ptRCut=ptRightEnd-vx*dROff-vz*dZOff;
Vector3d vecRCut=-vz.rotateBy(-dRAngle,vy);
Cut ctRight(ptRCut,vecRCut);
ctRight.setMustCut(TRUE); 

//Left cut
Point3d ptLCut=ptLeftEnd+vx*dLOff-vz*dZOff;
Vector3d vecLCut=-vz.rotateBy(dLAngle,vy);
Cut ctLeft(ptLCut,vecLCut);
//End of collecting global data

//Moving beams, and setting sizes
double dGenBmHeight;
if(_Map.hasEntity("bmSkirting1")){
	Entity ent = _Map.getEntity("bmSkirting1");
	Beam bmSkirting1=(Beam)ent;
	if(!bmSkirting1.bIsValid()){
		reportNotice("\n"+T("Error on beam creation"));
		return;
	}
	bmSkirting1.setExtrProfile(sExPr);
	bmSkirting1.setColor(32);

	//Moving new beam to its right position.
	bmSkirting1.transformBy(ptIns-bmSkirting1.ptCen());
	double dBmHeight=bmSkirting1.dD(vy);
	//Global variable for dispaly purposes only
	dGenBmHeight=dBmHeight;
	double dBmWidth=bmSkirting1.dD(vz);
	bmSkirting1.transformBy(-vy*dBmHeight*.5);
	bmSkirting1.transformBy(vz*dBmWidth*.5);

	//Cutting
	bmSkirting1.addTool(ctRight,TRUE);
	bmSkirting1.addTool(ctLeft,TRUE);

	bmSkirting1.assignToElementGroup(_Element0);

}
else{
	reportNotice("\n"+T("Error on beam creation"));
}

if(_Map.hasEntity("bmSkirting2")){
	Entity ent = _Map.getEntity("bmSkirting2");
	Beam bmSkirting2=(Beam)ent;
	if(!bmSkirting2.bIsValid()){
		reportNotice("\n"+T("Error on beam creation"));
		return;
	}
	bmSkirting2.setExtrProfile(sExPr);
	bmSkirting2.setColor(32);

	//Moving new beam to its right position.
	bmSkirting2.transformBy(ptIns-bmSkirting2.ptCen());
	double dBmHeight=bmSkirting2.dD(vy);
	double dBmWidth=bmSkirting2.dD(vz);
	bmSkirting2.transformBy(-vy*dBmHeight*1.5);
	bmSkirting2.transformBy(vz*dBmWidth*.5);

	//Cutting
	bmSkirting2.addTool(ctRight,TRUE);
	bmSkirting2.addTool(ctLeft,TRUE);

	bmSkirting2.assignToElementGroup(_Element0);


}
else{
	reportNotice("\n"+T("Error on beam creation"));
}


ptRCut.vis();ptLCut.vis();
_Pt0=ptIns;

//Display
Display ds(32);
double dDisp=U(500,20);
Point3d ptDsCen=ptIns+vx*(dWallLength*.5-dLOff-dROff)-vy*dGenBmHeight;
PLine pl(vz);
pl.addVertex(ptDsCen+vx*dDisp+vy*dGenBmHeight);
pl.addVertex(ptDsCen+vx*dDisp-vy*dGenBmHeight);
pl.addVertex(ptDsCen-vx*dDisp+vy*dGenBmHeight);
pl.addVertex(ptDsCen-vx*dDisp-vy*dGenBmHeight);
pl.close();
ds.draw(pl);







#End
#BeginThumbnail




#End
