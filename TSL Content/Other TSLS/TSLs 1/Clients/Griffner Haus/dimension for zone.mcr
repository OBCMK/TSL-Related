#Version 7
#BeginDescription
macro for dimensioning a sheet

to be used:
select the reference point
define the direction of the dimension line
select points which should be dimensioned
select actual sheet 

Info:CHG 07.12.2004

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
U(1,"mm");

int x,y,b,intCeck;
int zi[] = {1,2,3,4,5,6,7,8,9,10};

PropInt Fa(1,3,"color of text");
PropInt VM(2,8,"color of lines");
PropString VS (0,"HSB25","Stylname");
String tz[] = {"No","Yes"};
PropString TZ (1,tz,"change textdirection");
String vt[] = {"Typ1","Typ2","Typ3"};
PropString VT(2,vt,"typ of dimension");

if (_bOnInsert) {
 
	_Pt0 = getPoint("select referencepoints");
	Point3d ptLast = _Pt0;
	PrPoint zPr1 ("direction of dimension",ptLast);
	if (zPr1.go() == _kOk){
		Point3d zP1 = zPr1.value();
		_PtG.append(zP1);}

	while (1) {
		PrPoint ssP2("select points");
		if (ssP2.go()==_kOk) {
			ptLast = ssP2.value();
		_PtG.append(ptLast);
		}
		else { // no proper selection
			break; // out of infinite while
		}
	}
	_Sheet.append(getSheet());
	return;
}

// The length of array _Element could be zero on Preview button hit, with no entity added
if ((_Sheet.length()==0) ||  // check if TSL is attached to element, if not, do nothing
   (_PtG.length()<1) ) { // check if enough grippoints are added
      return;
}

Sheet shToUse = _Sheet[0]; // use the elToUse element reference further on

int shz = shToUse.myZoneIndex();
Element elToUse = shToUse.element();
int cDir = 1; //cDir == change direction

// Get the coordinate system of the element (with origin in _Pt0)

Vector3d vecShX = shToUse.vecX();
Vector3d vecShY = shToUse.vecY();
Vector3d vecShZ = shToUse.vecZ();

_PtG[0] = Line(_PtG[0],vecShZ).closestPointTo(_Pt0);

Point3d ptAH1 = Line(_PtG[0],vecShY).closestPointTo(_Pt0);
Point3d ptAH2 = Line(_PtG[0],vecShX).closestPointTo(_Pt0);

double cLen1 = (_Pt0 - ptAH2).length();
double cLen2 = (_Pt0 - ptAH1).length();
double cLen3 = (_Pt0 - _PtG[0]).length();

double WinA,WinB,DiffW;
WinA = atan(cLen1,cLen2);
WinB = 90 - WinA;
DiffW = WinA-WinB;

double x1 = _Pt0.X();/*_______*/	if (x1 < 0 ){ x1 = x1*-1;}
double x2 = _PtG[0].X();/*_______*/	if (x2 < 0 ){ x2 = x2*-1;}

double y1 = _Pt0.Z();/*_______*/	if (y1 < 0 ){ y1 = y1*-1;}
double y2 = _PtG[0].Z();/*_______*/	if (y2 < 0 ){ y2 = y2*-1;}
double cWin = 0;

if (x2 < x1 ){ cWin = 90 + DiffW;}
if (x2 < x1 & y1 < y2){ cWin = 180;}
if (x1 < x2 & y1 < y2){ cWin = 270 + DiffW;}

Vector3d vecBmX = vecShX.rotateBy(cWin-WinA,vecShZ);
Vector3d vecBmY = vecBmX.crossProduct(-vecShZ);

if (shz > 0 ){
	vecBmX = -vecBmX;
	vecBmY = -vecBmY;
}
else {
	cDir = 1;}

if (TZ == "Ja"){
	vecBmY = -vecBmY;
	vecBmX = -vecBmX;
}
int vTyp = 1;
if (VT == "Typ1"){ vTyp = 1;}
else if (VT == "Typ2"){ vTyp = 2;}
else { vTyp = 3;}
// move all grippoints to the surface of element, zone 0 (by subtracting the vecZZ component)
for (int i=1; i<_PtG.length(); i++) {
	_PtG[i] = _PtG[i] - vecShZ.dotProduct(_PtG[i]-_Pt0)*vecShZ;
	_PtG[i] = _PtG[i] - vecShZ.dotProduct(_PtG[i]-_Pt0)*vecShZ;
}

Point3d pnts[0];
pnts.append(_Pt0);
for (int i=1; i<(_PtG.length()); i++) {
	pnts.append(_PtG[i]);
}

assignToElementGroup(elToUse,TRUE,shz,'T');

Display dp2(VM);
String VSText = VS;
if (VSText == "" ){
	VSText = "HSB25";
	}
dp2.dimStyle(VSText);
dp2.showInDxa(TRUE);

DimLine dl1(_Pt0,vecBmX*cDir,vecBmY);
Dim dim1(dl1,pnts,"<>","{<>}",vTyp);
dp2.draw(dim1); 


#End
#BeginThumbnail



#End
