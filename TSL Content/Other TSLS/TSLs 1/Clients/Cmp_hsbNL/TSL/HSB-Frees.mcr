#Version 7
#BeginDescription
Deze tsl plaatst een frees op een balk. De frees heeft zal vanaf het invoegpunt naar de kop van de balk frezen. De breedte van de frees kan worden opgegeven, waardoor de frees niet per definitie tot het eind van de balk freest. De hoogte van frees geeft eigenlijk aan hoe diep de frees de balk in gaat.
Via de OPM kan de as van de frees gedraaid worden. De properties onder het gedeelte Align kunnen hier voor gebruikt worden (Align Z-axis; Flip Y-axis)

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");

PropDouble dHeight(0, U(70), T("Height"));
PropDouble dWidth(1, U(200), T("Width"));


if( _bOnInsert ){
	_Beam.append(getBeam(T("Select a beam")));
	_Pt0 = getPoint(T("Select start point"));
	
	showDialogOnce("|_Default|");
	return;
}

if( _Beam.length() == 0 ){eraseInstance(); return;}
Beam bm = _Beam[0];

_Pt0.vis();
_X0.vis(_Pt0,1);
_Y0.vis(_Pt0,3);
_Z0.vis(_Pt0,150);

Point3d ptBmCut = _Pt0 + _Z0 * (dHeight - .5*_H0);

Vector3d vx = bm.vecX();
if( vx.dotProduct(_Pt0 - bm.envelopeBody().ptCen()) < 0 ){
	vx = -vx;
}

BeamCut bmCut(ptBmCut, vx, _Y0, _Z0, abs(dWidth), 1.1*_W0, 1.1*abs(dHeight), abs(dWidth)/dWidth,0,-abs(dHeight)/dHeight);
bm.addTool(bmCut);

setMarbleDiameter(U(1));

#End
#BeginThumbnail


#End
