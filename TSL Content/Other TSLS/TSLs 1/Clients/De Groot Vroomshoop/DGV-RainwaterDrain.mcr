#Version 7
#BeginDescription
Displays a rainwater drain for a selected WALL. Height of drain is the same as the selected wall. 
User can also set:
     -Tube diameter
     -Distance from wall along vz (of wall)
     -Color
     -Display tube (Yes/No)
     -Name to display
     -DimStyle for name to display

v1.0: 24-Oct-2006: dr@hsb-cad.com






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
/*	
	Displays a rainwater drain for a selected WALL
	Author: David Rueda (dr@hsb-cad.com)
	Version: 1.0
	Date: 24-Oct-2006
	
*/

U(1,"mm");

PropDouble dDiam(0,U(80),T("Tube diameter"));
if( _Map.hasDouble("DIAMETER") ){
	double dDiamFromApplication = _Map.getDouble("DIAMETER");
	if( dDiamFromApplication > 0 ){
		dDiam.set(dDiamFromApplication);
	}
	_Map.removeAt("DIAMETER",TRUE);
}

PropDouble dDistance(1,U(25,1),T("Distance from wall "+"("+T("Starting in Zone ")+"0)"));
dDistance.setDescription(T("Distance measured from zone zero"));
PropInt nColor(0,3,T("Color"));
String sYesNo[]={T("Yes"),T("No")};
PropString sDispTube(0,sYesNo,T("Display tube"),0);
PropString sText(1,"H.w.a",T("Name"));
PropString sDimStyle(2, _DimStyles, T("DimStyle"));

if(_bOnInsert) {
	
	_Element.append(getElement(T("Select Element")));
	_Pt0=getPoint(T("Select Point"));
	showDialogOnce();
	return
}


 //Inserting blocks representing holes 
//Holes in female beam
if(_Element.length()==0){
	reportMessage("\n"+T("No Element selected"));
	eraseInstance();
	return
}

Element el=_Element0;
CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();

//Realigning insertion point
_Pt0 = _Pt0 + 
	vy*vy.dotProduct(csEl.ptOrg()-_Pt0) +
	vz*vz.dotProduct((csEl.ptOrg()+vz*dDistance)-_Pt0);
Point3d ptTube = _Pt0 + vz * .5*dDiam;

//Getting wall height
PLine plADTWallOutline = el.plEnvelope(el.ptOrg() -vz * .5 * el.zone(0).dH());plADTWallOutline.vis(1);
int n = plADTWallOutline.vertexPoints(TRUE).length();
if( plADTWallOutline.vertexPoints(TRUE).length() < 2 ){
	reportMessage(T("\nNot enough points found in wall envelope!"));
	return;
}
Body bdADTWall(plADTWallOutline,vz);

PlaneProfile ppSliceADTWall = bdADTWall.getSlice(Plane(_Pt0, vx));
PLine arPLSliceADTWall[] = ppSliceADTWall.allRings();
Point3d arPtSliceADTWall[0];
for( int i=0;i<arPLSliceADTWall.length();i++ ){
	arPtSliceADTWall.append(arPLSliceADTWall[i].vertexPoints(TRUE));
}
Line lnElY(_Pt0,vy);
arPtSliceADTWall = lnElY.orderPoints(arPtSliceADTWall);
if( arPtSliceADTWall.length() < 2 ){
	PlaneProfile ppSliceADTWall = bdADTWall.extractContactFaceInPlane(Plane(_Pt0, vx), U(1000));
	PLine arPLSliceADTWall[] = ppSliceADTWall.allRings();
	for( int i=0;i<arPLSliceADTWall.length();i++ ){
		arPtSliceADTWall.append(arPLSliceADTWall[i].vertexPoints(TRUE));
	}
	Line lnElY(_Pt0,vy);
	arPtSliceADTWall = lnElY.orderPoints(arPtSliceADTWall);
	if( arPtSliceADTWall.length() < 2 ){
		reportError(T("\nInternal error!\nSlice of ADT wall could not be calculated!"));
	}
}

double dWallHeight = vy.dotProduct(arPtSliceADTWall[arPtSliceADTWall.length() - 1] - arPtSliceADTWall[0]);

//Draw tube
Display dpTube(nColor);
if(sDispTube==sYesNo[0]){
	Body bdTube(ptTube, ptTube + _ZW * dWallHeight, .5*dDiam);
	Body bdTubeInside(ptTube, ptTube + _ZW * dWallHeight, .5*dDiam - U(5));
	bdTube.subPart(bdTubeInside);
	dpTube.draw(bdTube);
}

//Draw text and rectangle
Display ds(nColor);

//Text
ds.dimStyle(sDimStyle);
ds.draw(sText,_Pt0+vx*(dDiam*.5+U(25,1))+vz*dDiam*.5,vx,-vz,1,0);

assignToElementGroup(el, TRUE, 0, 'T');



#End
#BeginThumbnail







#End
