#Version 7
#BeginDescription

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

double dEps = U(0.01, "mm");

//Properties
PropDouble dWidth(0, U(1200), T("Width"));
PropDouble dLength(1, U(1200), T("Length"));



//Insert
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	
	_Pt0 = getPoint(T("Select center of shower base"));
	
	showDialogOnce("|_Default|");
	return;
}

//Check selected items
if( _Element.length() == 0 ){eraseInstance(); return;}

//Define a usefull set of variables
Display dp(-1);

Element el = _Element[0];
CoordSys csEl = el.coordSys();

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Point3d ptTL = _Pt0 - vx * .5 * dWidth + vy * .5 * dLength;
Point3d ptBL = ptTL - vy * dLength;
Point3d ptBR = ptBL + vx * dWidth;
Point3d ptTR = ptBR + vy * dLength;

PLine plShowerBase(ptTL,ptBL,ptBR,ptTR);
plShowerBase.close();

PLine plShowerBaseTLtoBR(ptTL, ptBR);
PLine plShowerBaseBLtoTR(ptBL, ptTR);

dp.color(3);
dp.draw(plShowerBase);
dp.draw(plShowerBaseTLtoBR);
dp.draw(plShowerBaseBLtoTR);
#End
#BeginThumbnail

#End
