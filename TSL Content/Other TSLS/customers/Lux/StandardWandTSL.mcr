#Version 6
#BeginDescription
#Version 1.0 vom 04.11.2003
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
// © 2003 Thorsten Huck hsb-Systems gmbh
U(1,"mm");

if (_bOnInsert){
    // select 1 element
   _Element.append(getElement(T("Wand wählen:")));
   //Einfügepunkt
   _Pt0 = getPoint(T("Punkt wählen:"));
   //optional zusätzlicher Griff
   //_PtG.append(getPoint(T("Griffpunkt wählen:"));
   return;
}

// erase entity if no element available
if (_Element.length()<1) {
	eraseEntity();
	return;
}

// use the el element reference further on
Element el[0]; 							// die gewählten Elemente
for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);	
CoordSys cs[0];						//Koordinatensysteme der Elemente
for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());
ElemZone elZo0[0];						//Zone 0 der Elemente
for (int i=0; i<el.length(); i++)   elZo0.append(el[i].zone(0));
Point3d p0[0];							//Ursprung der Elemente
Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());	vx[0].vis(p0[0],1);
	vy.append(cs[i].vecY());	vy[0].vis(p0[0],3);
	vz.append(cs[i].vecZ());	vz[0].vis(p0[0],150);
}

Beam arBeam[0];
arBeam = el[0].beam();

//set ElemThickness
double dElemD[0];
dElemD.append(el[0].dPosZOutlineFront() - el[0].dPosZOutlineBack());

//START find all verical and horizontal beams and sort it from ptOrg____________________________
Beam bmV[0], bmH[0], bmHTop[0], bmHBot[0], bmTemp;
for (int i = 0; i < arBeam.length(); i++) {
//arBeam[i].ptCen().vis(4);
	//find verticals
	if (arBeam[i].vecX().isParallelTo(_ZW)) {
		bmV.append(arBeam[i]);
		//bmV[bmV.length()-1].ptCen().vis(bmV.length()-1);
	}
	else if (arBeam[i].name("beamcode").token(0) == "U" ||
	           arBeam[i].name("beamcode").token(0) == "O") {
		bmH.append(arBeam[i]);
	}
}

//sort verticals
for (int i = 0; i < bmV.length(); i++) {
	for (int j = 0 ; j < bmV.length() - 1; j++) {
		if ( vx[0].dotProduct(bmV[j].ptCen() - p0[0]) > 
		    vx[0].dotProduct(bmV[j+1].ptCen() - p0[0])) {
			bmTemp = bmV [j+1];
			bmV [j+1] = bmV [j];
			bmV [j] = bmTemp;
		}
	}
}
//sort horizontals
for (int i = 0; i < bmH.length(); i++) {
	for (int j = 0 ; j < bmH.length() - 1; j++) {
		if ( vy[0].dotProduct(bmH[j].ptCen() - p0[0]) > 
		    vy[0].dotProduct(bmH[j+1].ptCen() - p0[0])) {
			bmTemp = bmH [j+1];
			bmH [j+1] = bmH [j];
			bmH [j] = bmTemp;
		}
	}
}
//sort top and bottom horizontals
for (int i = 0; i < bmH.length(); i++) {
	if (bmH[i].name("beamcode").token(0) == "U") bmHBot.append(bmH[i]);
	else if (bmH[i].name("beamcode").token(0) == "O") bmHTop.append(bmH[i]);
}
//END find all verical and horizontal beams and sort it from ptOrg______________________________

// get outline in planview of wall 0
PLine pl0 = el[0].plOutlineWall();

// collect points of polyline 0
Point3d pPl0[] = pl0.vertexPoints(TRUE);

//move pt0 to outer edge of polyline
_Pt0=pl0.closestPointTo(_Pt0);
#End
#BeginThumbnail

#End
