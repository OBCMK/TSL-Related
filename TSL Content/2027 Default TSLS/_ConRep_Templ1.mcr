#Version 7
#BeginDescription
KR: 21-10-05: Bugfix in determining coordinate transformation for creating beams.
KR: 12-9-05: automatic module assignment added, automatic erase added.
KR: 4-9-05: initial template for construction repair.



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
//{{STIL: construction repair template insert location}}

// prevent this instance from being erased with _Beam0
setEraseAndCopyWithBeams(_kNoBeams);

if (_bOnCheckConRepair0) {
  int bKeep = _Beam0.hasDimensions(_st_Len0,_st_WF0, _st_HF0 ,_st_dTol);
  if (bKeep) {
	TslInst subAss = _Beam0.subAssembly();
	if (subAss.bIsValid() ) bKeep = FALSE; // the _Beam0 already belongs to a subassembly 
  }
  if (!bKeep) eraseInstance();
  return;
}

if (_bOnCheckConRepair1) {

  Beam bm0 = _Beam0;
  int nNumBeam1 = _st_arBoxDim.length()/4; // the length is a multiple of 4, each set of 4 represents one beam
  Beam arBm1[0];
  Beam bmPot[0];

  int bKeep = TRUE;
  if (bKeep) {
    // first do an efficient filter step
    bmPot = bm0.filterBeamsCenterDistanceYZRange(_Beam,_st_dYZ0Range,_st_dTol);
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


  // from the set of beams found, now collect the element numbers, and the module names
  String arElemNumberNew[0];
  String arModuleNameNew[0];
  if (TRUE) {
	for (int b=0; b<arBm1.length(); b++) {
		String str;
		Element el = arBm1[b].element();
		if (el.bIsValid()) str = el.number();
		arElemNumberNew.append(str);
		str = arBm1[b].module();
		arModuleNameNew.append(str);
	}
  }

  // check implementation invariants
  if (_st_arEraseFlag.length()!=arBm1.length()) { reportNotice("\n"+scriptName()+" has configuration error 1"); return; }
  if (_st_arElemNumber.length()!=arBm1.length()) { reportNotice("\n"+scriptName()+" has configuration error 2"); return; }
  if (_st_arModuleName.length()!=arBm1.length()) { reportNotice("\n"+scriptName()+" has configuration error 3"); return; }
  if (arElemNumberNew.length()!=arBm1.length()) { reportNotice("\n"+scriptName()+" has configuration error 4"); return; }
  if (arModuleNameNew.length()!=arBm1.length()) { reportNotice("\n"+scriptName()+" has configuration error 5"); return; }

  // from the set of identified beams, erase the ones that are specified in the _st_arEraseFlag
  if (TRUE) {
	int nErased =0;
	for (int i=0; i<_st_arEraseFlag.length(); i++) { 
	  int bErase =_st_arEraseFlag[i];
	  if (bErase) {
	  	arBm1[i].dbErase();
		nErased++;
        }
	}
   	if (nErased>0) reportMessage("\n" + scriptName() + T(": |Number of beams erased:| ")+nErased);
}

  // loop over the map and create the new beams
  if (TRUE) {
  	// first transform the map from to the location of _Beam0
  	CoordSys csEcs(_PtE, _XE, _YE, _ZE);
	_st_map.transformBy(csEcs);

  	int nAdded =0;
  	int nAddedToModules =0;
  	for (int m=0; m<_st_map.length(); m++) {
		String strObject = _st_map.keyAt(m);
		if (!_st_map.hasMap(m)) { reportNotice("\n"+scriptName()+" has configuration error 6"); continue; }
		Map mpObject = _st_map.getMap(m);
	
		Map mpExtData = mpObject.getMap("ExtData");
		
		// since we need to create the beams in the new elements, we need to map the element numbers
		String strElNr = mpExtData.getString("ElementName");
		if (strElNr!="") { // the recorded beam belonged to an element
			int nInd = _st_arElemNumber.find(strElNr);
			String strElNew;
			if (nInd>=0) { // the old element was recognised as one of the elements of the beams
				strElNew = arElemNumberNew[nInd]; // find the new name
			}
			else {
				reportNotice("\n"+scriptName()+" warning:"); 
				reportNotice("Recorded beam "+m+ " in map not added to an element because element was not found. "); 
			}
			mpExtData.setString("ElementName",strElNew); // replace the key in the map Extdata 
			mpObject.setMap("ExtData",mpExtData); // replace the submap ExtData in the object
		}
		
		// keep track of the module that this new beam needs to be created with
		String strModule = mpExtData.getString("Module");

		// now create the beam
		Entity ent; ent.dbCreate(strObject, mpObject);
		if (ent.bIsValid()) nAdded++;
		
		if ( (ent.bIsValid()) && (strModule!="") ) { // the original beam belonged to a module
			// find out if we know how to map the module
			int nInd = _st_arModuleName.find(strModule);
			String strModuleNew;
			if (nInd>=0) { // the old module was recognised as an already mapped module
				strModuleNew = arModuleNameNew[nInd]; // find the new name
			}
			else { // the old module did not exist yet, so create a new one
				strModuleNew = ent.handle();
				// also make sure we can map next beams to the same one
				_st_arModuleName.append(strModule);
				arModuleNameNew.append(strModuleNew);
 				reportMessage("\n" + scriptName() + T(": |New module added| ")+strModuleNew);
			}
			GenBeam gb = (GenBeam)ent;
			if (gb.bIsValid()) {
				gb.setModule(strModuleNew);
				nAddedToModules++;
			}
		}
	}
 	if (nAdded>0) reportMessage("\n" + scriptName() + T(": |Number of beams created:| ")+nAdded);
	if (nAddedToModules>0) reportMessage("\n" + scriptName() + T(": |and added to a module:| ")+nAddedToModules);
  }

}

// if there are already beams in the list defined, automatically erase this instance then
if (_st_map.length()>0) eraseInstance();


#End
#BeginThumbnail

#End
