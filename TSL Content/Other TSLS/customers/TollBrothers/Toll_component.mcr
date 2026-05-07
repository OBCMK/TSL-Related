#Version 7
#BeginDescription
2.2: KR: 27feb07: added additional report when top or bottom plate intersect.
2.1: KR: 31jan07: on element contructed, delete also the generated beams which intersect my own beams. Also added properties to control the behaviour.
2.0: KR: 29jan07: added the stretching of the vertical beams to top and bottom plate.
1.0: KR: 25jan07: Initial attempt of a component TSL for Toll. It will give construction directives to the generte contruction step.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
U(1,"inch");

String arStrYN[] = {T("|Yes|"),T("|No|")}; // keep Yes as first array argument

PropString pStretchBeams(0,arStrYN,"Stretch beams");
pStretchBeams.setDescription("During generate construction stretch my vertical beams to the generated top and bottom plates.");

PropString pDeleteBeams(1,arStrYN,"Erase intersecting beams");
pDeleteBeams.setDescription("During generate construction erase the generated beams that have an intersection with my beams.");

PropInt pColor(0,3,"Color index for my beams");
pColor.setDescription("My beams are colored with the color defined by the index. Color -1 means the color of this TSL instance.");

if (_bOnInsert) {
	
  PrEntity ssE("select a set of beams", Beam());
  if (ssE.go()) {
    _Beam = ssE.beamSet();
    reportMessage ("\nNumber of beams selected: " + _Beam.length());
  }

  if (_Beam.length()==0) eraseInstance();
  return;

}

// interprete flags
int bStretchBeams = (pStretchBeams == arStrYN[0]);
int bDeleteBeams = (pDeleteBeams == arStrYN[0]);


// erase this Tsl instance if the beams are erased
if (_Beam.length()==0) {
	eraseInstance();
	return;
}

_Pt0 = _Beam[0].ptCen();

// Find the element from the beams. There should only be one. If 2 different elements are found, report error, and stop execution.
Element elFromBeams;
for (int b=0; b<_Beam.length(); b++) 
{
	Element el = _Beam[b].element();
	if (!elFromBeams.bIsValid()) elFromBeams = el;
	else if (el.bIsValid()) {
		if (el!=elFromBeams) {
			reportNotice("\nBeams belong to different elements in "+scriptName());
			return;
		}
	}
}

if (!elFromBeams.bIsValid()) {
	reportNotice("\nNo element found from the beams in "+scriptName());
	return;
}

// add the panhand to all beams in the set
for (int b=0; b<_Beam.length(); b++) {
	_Beam[b].setPanhand(elFromBeams);
}

// add the module to all beams in the set
for (int b=0; b<_Beam.length(); b++) {
	_Beam[b].setModule(_Beam[0].handle());
}

// add the color to all beams in the set
for (int b=0; b<_Beam.length(); b++) {
	_Beam[b].setColor(pColor);
}

// element coordinate system
CoordSys csEl = elFromBeams.coordSys();
Vector3d vecXEl = csEl.vecX();
Vector3d vecYEl = csEl.vecY();
Vector3d vecZEl = csEl.vecZ();
Point3d ptOrgEl = csEl.ptOrg();

// filter out the vertical beams, and check that I have at least one.
Beam bmVertical[] = vecYEl.filterBeamsParallel(_Beam);
bmVertical = vecXEl.filterBeamsPerpendicularSort(bmVertical);
if (bmVertical.length()==0) {
	reportNotice("\nNo vertical beams found in "+scriptName());
	return;
}

// find the left point of the no stud distribution range
Beam bmLeft = bmVertical[0];
double dSizeLeft = bmLeft.dD(vecXEl);
Point3d ptLeft = bmLeft.ptCen() - 0.5*dSizeLeft*vecXEl;
ptLeft.vis();

// find the right point of the no stud distribution range
Beam bmRight = bmVertical[bmVertical.length()-1];
double dSizeRight = bmRight.dD(vecXEl);
Point3d ptRight = bmRight.ptCen() + 0.5*dSizeRight*vecXEl;
ptRight.vis();

// set the no stud distribution range
elFromBeams.setRangeNoDistributionStud(ptLeft,ptRight);

// and also adjust the location of the TSL.
_Pt0 = 0.5*(ptLeft+ptRight);

// write my own filter of the beamset that keeps only those that have a face in common with zone 1.
// Zone 1 starts at the top of zone0, which is also the plane of the origin point of the element.
Beam bmTouchingZone1[0];
for (int b=0; b<bmVertical.length(); b++) {
	Beam bm = bmVertical[b];
	double dSizeBeam = bm.dD(vecZEl);
	double dDistToZone1 = vecZEl.dotProduct(ptOrgEl - bm.ptCen()) - 0.5*dSizeBeam;
	if (abs(dDistToZone1)<U(0.1)) {
		bmTouchingZone1.append(bm);
	}
	else if (_bOnDebug) {
		reportNotice("\nSome beams do not touch zone1 in "+scriptName());
	}
}

// for the beams which touch the zone1, add a construction directive to allow the sheeting to be cut.
int nZone = 1;
for (int b=0; b<bmTouchingZone1.length(); b++) {
	bmTouchingZone1[b].ptCen().vis(2);
	elFromBeams.setSheetCutLocation(nZone, bmTouchingZone1[b].ptCen());
}

// for the vertical beams of my set, stretch them to the top and bottom of the frame
if (bStretchBeams && (_bOnElementConstructed || _bOnRecalc) ) {
	
	Beam myVerticalBeams[] = vecXEl.filterBeamsPerpendicularSort(_Beam);
	
	Beam arOtherElementBeams[] = elFromBeams.beam();
	
	// from the list of beam, remove my own beams vertical beams
	for (int b=0; b<myVerticalBeams.length(); b++) {
		arOtherElementBeams= myVerticalBeams[b].filterGenBeamsNotThis(arOtherElementBeams);
	}

	// for the remaining beams, find the beam to strech to
	for (int b=0; b<myVerticalBeams.length(); b++) {
		for (int nSide=0; nSide<2; nSide++) { // loop for positive and negative side
		
			Beam bm = myVerticalBeams[b];
			Point3d ptBm = bm.ptCen();
			Vector3d vecBm = bm.vecX();
			if (nSide==1) vecBm = -vecBm;
			Beam arBeamHit[] = bm.filterBeamsHalfLineIntersectSort(arOtherElementBeams, ptBm ,vecBm );
			// loop over the hit beams, and find the first top or bottom plate
			for (int i=0; i<arBeamHit.length(); i++) {
				
				Beam bmHit = arBeamHit[i]; // take first beam from filtered list because it is closest.
				int nBeamType = bmHit.type();
				if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate) {
					bm.stretchDynamicTo(bmHit);
					break; // out of inner for loop, only stretch to one
				}
			}
			
		}
	}
}


// for the generated beams check if they are intersecting with my own set of beams
if (bDeleteBeams && (_bOnElementConstructed || _bOnRecalc) ) {
	
	Beam myBeams[0];
	for (int b=0; b<_Beam.length(); b++) myBeams.append(_Beam[b]);
		
	Beam arOtherElementBeams[] = elFromBeams.beam();
	
	// from the list of beam, remove my own beams
	for (int b=0; b<myBeams.length(); b++) {
		arOtherElementBeams= myBeams[b].filterGenBeamsNotThis(arOtherElementBeams);
	}

	// for the remaining beams, find if there is an intersection with one of my own beams
	double dShorten = U(0.5); // half an inch on both sides
	for (int b=0; b<myBeams.length(); b++) {
		
		Beam bm = myBeams[b];
		// to find the intersection of my beam, shorten the body of my beam with pShorten distance
		Body bdShort(bm.ptCen(), bm.vecX(), bm.vecY(), bm.vecZ(), bm.dL()-2*dShorten, bm.dW(), bm.dH()); 
		Beam arBeamIntersect[] = bdShort.filterGenBeamsIntersect(arOtherElementBeams);
			
		// the beams that do intersect, remove from the array for the next search, and dbErase
		for (int i=0; i<arBeamIntersect.length(); i++) {
			Beam bmIntersect = arBeamIntersect[i];
			
			int nBeamType = bmIntersect.type();
			if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate) {
				reportNotice("\nElement "+elFromBeams.number()+" of type "+elFromBeams.code()+" has intersecting beams.");
			}
			else { // this beam is allowed to be erased
				arOtherElementBeams= bmIntersect.filterGenBeamsNotThis(arOtherElementBeams);
				bmIntersect.dbErase();
			}
		}
		
	}
}






#End
#BeginThumbnail



#End
