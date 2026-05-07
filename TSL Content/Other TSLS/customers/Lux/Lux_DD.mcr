#Version 7
#BeginDescription
Version 1.1   Datum: 15.07.05     AL
   - Über ein Eingabefenster ist Breite, Höhe, RefX und RefY des DD einzugeben
   - Bezugspunkt ist nun ein zu wählender REF-Punkt
   - Für die Bemassung im Layout ist eine "LayoutBemassung" mit einem TSL-Filter in die Vorlage einzufügen
#Version 1.0   Datum: 09.12.03     Author: TH
Dieses TSL definiert Aussparungen.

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
PropDouble ddB ( 0, U(0), "Breite");
PropDouble ddH ( 1, U(0), "Höhe");
PropDouble ddRX ( 2, U(0), "Relativ-X (links unten)");
PropDouble ddRY ( 3, U(0), "Relativ-Y (links unten)");
setExecutionLoops(2);
if(_bOnInsert) {
   _Element.append(getElement("\n" + T("Element wählen")));
   _Pt0 = getPoint("\n" + T("RefPunkt wählen"));
   showDialog(); 
}

// use the el element reference further on
Element el[0]; 
for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
CoordSys cs[0];
for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());

Point3d p0[0];

Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());
	vy.append(cs[i].vecY());
	vz.append(cs[i].vecZ());
}

_Pt0.setZ(p0[0].Z());
 _Pt0.vis(3); 

assignToElementGroup(el[0],TRUE,0,'Z');

PLine plA(_ZW);
plA.addVertex(_Pt0 + ddRX *_XW + ddRY * _YW);  // LU
plA.addVertex(_Pt0 + ddRX *_XW + (ddRY + ddH) * _YW); // LO
plA.addVertex(_Pt0 + (ddRX + ddB) *_XW + (ddRY + ddH) * _YW); // RO
plA.addVertex(_Pt0 + (ddRX + ddB) *_XW + ddRY  * _YW); // RU
plA.addVertex(_Pt0 + ddRX  *_XW + ddRY  * _YW);  // LU
plA.addVertex(_Pt0 + (ddRX + ddB) *_XW + (ddRY + ddH) * _YW);  // RO

Display  dpPlan(252);
dpPlan.addViewDirection(_ZW);
dpPlan.draw(plA);

//add TSL-Filter dimensioning
_Map.setPoint3d("pLayoutDimL", (_Pt0 + ddRX *_XW + ddRY * _YW));  // LU
_Map.setPoint3d("pLayoutDimR", (_Pt0 + (ddRX + ddB) *_XW + (ddRY + ddH) * _YW));  // RO
	



#End
#BeginThumbnail

#End
