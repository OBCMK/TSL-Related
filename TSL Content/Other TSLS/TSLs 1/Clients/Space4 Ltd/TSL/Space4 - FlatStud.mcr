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
double dEps = Unit(0.01,"mm");

String arSSideInEl[] = {T("|Front|"), T("|Back|")};
int arNSide[] = {1,-1};
PropString sSideInEl(0, arSSideInEl, T("|Side of flat stud in element|"));
int nSideInEl = arNSide[arSSideInEl.find(sSideInEl,0)];

String arSSideOfPt0[] = {T("|Right|"), T("|Left|")};
PropString sSideOfPt0(1, arSSideOfPt0, T("|Side of flat stud of insertion point|"));
int nSideOfPt0 = arNSide[arSSideOfPt0.find(sSideOfPt0,0)];

PropInt nColorStuds(0, 2, T("|Color of studs|"));

if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	_Pt0 = getPoint(T("|Select an insertion point|"));
	showDialogOnce("|_Default|");
	return;
}

// Find among all the _Element entries the element which is closest to _Pt0.
// The _bOnElementListModified will be TRUE after wall-splitting-in-length, or integrate tsl as tooling to element.
if (_bOnElementListModified && (_Element.length()>1)) // at least 2 items in _Element array
{
   reportMessage("\n"+scriptName()+" bOnElementListModified value: "+_bOnElementListModified);
   
   // now find closest among these elements, for that project the point into the XY plane of each element
   int nIndexWinner = -1;
   double dDistWinner;
   for (int e=0; e<_Element.length(); e++) {
      Element elE = _Element[e];
      CoordSys csElE = elE.coordSys(_Pt0);
      Point3d ptE = csElE.ptOrg(); // project point into XY plane of elE
      PlaneProfile ppEn = PlaneProfile(elE.plEnvelope());
      // but if point is not inside the envelope, find the closest point on the envelope
      if (ppEn.pointInProfile(ptE)!=_kPointInProfile) ptE = ppEn.closestPointTo(ptE);
      double dDistE = Vector3d(ptE-_Pt0).length();
      if (nIndexWinner==-1 || dDistE<=dDistWinner) {
         nIndexWinner = e;
         dDistWinner = dDistE;
      }
   }
   if (nIndexWinner>0) { // the new winner is has not index 0 (or -1)
      Element elNew = _Element[nIndexWinner];
      Element elOld = _Element[0];
      reportMessage("\n"+scriptName()+" moved from "+elOld.number()+ " to "+elNew.number());
      _Element[0] = elNew; // overwrite 0 entry will replace the existing reference to elem0
   }
}


if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
CoordSys csEl = el.coordSys();

assignToElementGroup(el);

//Project _Pt0 on front of element
_Pt0 += csEl.vecZ() * csEl.vecZ().dotProduct(el.ptOrg() - _Pt0) + csEl.vecY() * csEl.vecY().dotProduct(el.ptOrg() - _Pt0);
//Place _Pt0 at right side of element
if( nSideInEl < 0 ){// = Back
	_Pt0 -= csEl.vecZ() * el.zone(0).dH();
}



//Remove previously created beams
if( _Map.hasEntity("bmStud") ){
	Entity ent = _Map.getEntity("bmStud");
	ent.dbErase();
}
if( _Map.hasEntity("bmFlatStud") ){
	Entity ent = _Map.getEntity("bmFlatStud");
	ent.dbErase();
}
_Map = Map();

Beam arBm[] = el.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.beamCode() == "FS" ){
		if( abs(csEl.vecX().dotProduct(bm.ptCen() - _Pt0)) < U(100) ){
			bm.dbErase();
		}
	}
}
arBm.setLength(0);
arBm.append(el.beam());


//Create beams
Point3d ptBm = _Pt0 + csEl.vecY() * U(200);
Beam bmStud;
bmStud.dbCreate(ptBm, csEl.vecY(), nSideInEl * csEl.vecX(), -nSideInEl * csEl.vecZ(), U(100), el.dBeamHeight(), el.dBeamWidth(), 1, -nSideOfPt0, 1);
bmStud.setColor(nColorStuds);
bmStud.setBeamCode("FS");
_Map.setEntity("bmStud", bmStud);
bmStud.assignToElementGroup(el, TRUE, 0, 'Z');
Beam bmFlatStud;
bmFlatStud.dbCreate(ptBm, csEl.vecY(), -nSideInEl * csEl.vecZ(), -nSideInEl * csEl.vecX(), U(100), el.dBeamHeight(), el.dBeamWidth(), 1, 1, -nSideOfPt0);
bmFlatStud.setColor(nColorStuds);
bmFlatStud.setBeamCode("FS");
_Map.setEntity("bmFlatStud", bmFlatStud);
bmFlatStud.assignToElementGroup(el, TRUE, 0, 'Z');

Beam arBmNew[] = {bmStud, bmFlatStud};

//Stretch beams
int arBMinSet[] = {FALSE, FALSE};
int arBMaxSet[] = {FALSE, FALSE};
double arDDistMin[2];
double arDDistMax[2];
Beam arBmMin[2];
Beam arBmMax[2];

for( int i=0;i<arBmNew.length();i++ ){
	Beam bmNew = arBmNew[i];
	Line lnBmNewX(bmNew.ptCen(), bmNew.vecX());
	
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		Body bdBm = bm.realBody();
		
		if( bm.vecX().isParallelTo(csEl.vecY()) )continue;
		Point3d ptBmMin = bdBm.ptCen() - bm.vecX() * .5 * bdBm.lengthInDirection(bm.vecX());
		Point3d ptBmMax = bdBm.ptCen() + bm.vecX() * .5 * bdBm.lengthInDirection(bm.vecX());
		
		Point3d ptIntersect = lnBmNewX.intersect(Plane(bm.ptCen(), csEl.vecZ().crossProduct(bm.vecX())),0);
		if( (csEl.vecX().dotProduct(ptIntersect - ptBmMin) * csEl.vecX().dotProduct(ptIntersect - ptBmMax)) > 0 )continue;
		
		double dDist = csEl.vecY().dotProduct(ptIntersect - bmNew.ptCen());
		if( dDist <= 0 ){
			if( !arBMinSet[i] ){
				arBMinSet[i] = TRUE;
				arDDistMin[i] = dDist;
				arBmMin[i] = bm;
			}
			else{
				if( (dDist-arDDistMin[i]) > dEps ){
					arDDistMin[i] = dDist;
					arBmMin[i] = bm;
				}
			}
		}
		else{
			if( !arBMaxSet[i] ){
				arBMaxSet[i] = TRUE;
				arDDistMax[i] = dDist;
				arBmMax[i] = bm;
			}
			else{
				if( (arDDistMax[i] - dDist) > dEps ){
					arDDistMax[i] = dDist;
					arBmMax[i] = bm;
				}
			}
		}			
	}
	
	bmNew.stretchDynamicTo(arBmMin[i]);
	bmNew.stretchDynamicTo(arBmMax[i]);	
}




#End
#BeginThumbnail



#End
