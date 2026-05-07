#Version 7
#BeginDescription
KR: 18-9-07: set the ECS when the matching beams are found.
KR: 30-8-04: initial template for S-type works for any set of beams.
KR: 24-8-04: initial template for S-type works only for 2 beams.


#End
#Type S
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//{{STIL: subassembly template insert location}}

if (_bOnCheckSubAssembly0) {
  int bKeep = _Beam0.hasDimensions(_st_Len0,_st_WF0, _st_HF0 ,_st_dTol);
  if (bKeep) {
	TslInst subAss = _Beam0.subAssembly();
	if (subAss.bIsValid() ) bKeep = FALSE; // the _Beam0 already belongs to a subassembly 
  }
  if (!bKeep) eraseInstance();
  return;
}

if (_bOnCheckSubAssembly1) {

	Beam bm0 = _Beam0;
	int nNumBeam1 = _st_arBoxDim.length()/4; // the length is a multiple of 4, each set of 4 represents one beam
	Beam arBm1[0];
	Beam bmPot[0];

	int bKeep = TRUE;
	if (bKeep) {
		// first do an efficient filter step
		bmPot = bm0.filterBeamsCenterDistanceYZRange(_Beam,_st_dYZ0Range,_st_dTol);
		bmPot = bm0.filterGenBeamsNotInSubAssembly(bmPot); // keep only non subass beams
		bmPot = bm0.filterGenBeamsNotThis(bmPot); // keep beams not equal to bm0
		bmPot = bm0.filterBeamsBoxLocation(bmPot,_st_WF0,_st_arBoxDim,_st_dTol);
			  
		// only take the first set
		if (bmPot.length()>=nNumBeam1) {
			arBm1.setLength(nNumBeam1+1);
			arBm1[0] = bm0;
			for (int b=0; b<nNumBeam1; b++) {
				arBm1[b+1] = bmPot[b];
			}
		}
		else bKeep = FALSE;
	}
		
	// We know now if this set of beams matches the configuration that is described.
	if (!bKeep) {
		eraseInstance();
		return;
	}
	
	bmPot.setLength(nNumBeam1); // since we keep, the bmPot.length()>=nNumBeam1
	CoordSys arTrans[] = bm0.coordSysBeamsBoxLocation(bmPot,_st_WF0,_st_arBoxDim,_st_dTol);
	if (arTrans.length()>0) {
		CoordSys tr = arTrans[0];
		// It is essential to set the ECS to the correct transformation for beam recording
		_PtE = tr.ptOrg();
		_XE = tr.vecX();
		_YE = tr.vecY();
		_ZE = tr.vecZ();
	}
	else {
		eraseInstance();
		return;
	}
	
	_Beam = arBm1; // take over array of beams
	_Sheet.setLength(0);
	_Element.setLength(0);
	_Element.append(bm0.element());
	return;
}

setSubAssemblyName(scriptName());
String str = subAssemblyName();

if (_Element.length()==0) return;
Element el =_Element[0];
exportWithElementDxa(el);
assignToElementGroup(el);

//reportMessage("\nGenBeam length is "+_GenBeam.length());


#End
#BeginThumbnail


#End
