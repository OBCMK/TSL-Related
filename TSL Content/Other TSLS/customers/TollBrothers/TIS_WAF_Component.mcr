#Version 8
#BeginDescription
Version 2.81:RL:Jan 26 2010: Will return on element deleted
Version 2.80 Removed some reporting
Version 2.79 Also recalcs stapling TSL
Version 2.78 Bugfix in recalc of nailing TSL
Version 2.77 Will recalc Nailing TSL
Verison 2.76 Re-insertion of Grading
Version 2.75 Fixed Single components
Version 2.74 Simplified code
Version 2.73 Adds section size in module name for single PSLs
Version 2.72 Sets BeamCode to "MOD"
Version 2.71 Will now treat single PSL's differently. Outputs module name as PSL_...
Version 2.7 Assign to element group
Version 2.6 Will now try to break up the modules in 2 when no match is found on the first try for the module name
Version 2.5 Jan 3 08, Will not stretch _kSFSupporting Beams to the top plate
2.4 RL: 05Dec07: Important change in component naming
2.3: RL: 19nov07: Added some specific module names for Toll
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
#FileState 0
#MajorVersion 2
#MinorVersion 81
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

//Toll Component Codes
String arFound[0];
String arComponentCode[0];

arFound.append("Wall_Width:3.5_dD:-1.5");
arComponentCode.append("2x4_S1");
arFound.append("Wall_Width:3.5_dD:-1.5-1.5");
arComponentCode.append("2x4_S2");
arFound.append("Wall_Width:3.5_dD:-1.5-1.5-1.5");
arComponentCode.append("2x4_S3");
arFound.append("Wall_Width:3.5_dD:-1.5-1.5-1.5-1.5");
arComponentCode.append("2x4_S4");
arFound.append("Wall_Width:3.5_dD:-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x4_S5");
arFound.append("Wall_Width:3.5_dD:-1.5-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x4_S6");
arFound.append("Wall_Width:3.5_dD:-1.5-1.5-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x4_S7");
arFound.append("Wall_Width:3.5_dD:-1.5-1.5-1.5-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x4_S8");

arFound.append("Wall_Width:5.5_dD:-1.5");
arComponentCode.append("2x6_S1");
arFound.append("Wall_Width:5.5_dD:-1.5-1.5");
arComponentCode.append("2x6_S2");
arFound.append("Wall_Width:5.5_dD:-1.5-1.5-1.5");
arComponentCode.append("2x6_S3");
arFound.append("Wall_Width:5.5_dD:-1.5-1.5-1.5-1.5");
arComponentCode.append("2x6_S4");
arFound.append("Wall_Width:5.5_dD:-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x6_S5");
arFound.append("Wall_Width:5.5_dD:-1.5-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x6_S6");
arFound.append("Wall_Width:5.5_dD:-1.5-1.5-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x6_S7");
arFound.append("Wall_Width:5.5_dD:-1.5-1.5-1.5-1.5-1.5-1.5-1.5-1.5");
arComponentCode.append("2x6_S8");

arFound.append("Wall_Width:3.5_dD:-1.5-LAD-1.5");
arComponentCode.append("LAD4");
arFound.append("Wall_Width:5.5_dD:-1.5-LAD-1.5");
arComponentCode.append("LAD6");

//U ladders
arFound.append("Wall_Width:3.5_dD:-1.5-3.5-1.5");
arComponentCode.append("4U4");
arFound.append("Wall_Width:3.5_dD:-1.5-5.5-1.5");
arComponentCode.append("4U6");
arFound.append("Wall_Width:5.5_dD:-1.5-3.5-1.5");
arComponentCode.append("6U4");
arFound.append("Wall_Width:5.5_dD:-1.5-5.5-1.5");
arComponentCode.append("6U6");

//2x4 wall L types
arFound.append("Wall_Width:3.5_dD:-3.5-1.5");
arComponentCode.append("4L4");
arFound.append("Wall_Width:3.5_dD:-1.5-3.5");
arComponentCode.append("4L4");
arFound.append("Wall_Width:3.5_dD:-1.5-5.5");
arComponentCode.append("4L6");
arFound.append("Wall_Width:3.5_dD:-5.5-1.5");
arComponentCode.append("4L6");
//2x4 wall L types
arFound.append("Wall_Width:5.5_dD:-3.5-1.5");
arComponentCode.append("6L4");
arFound.append("Wall_Width:5.5_dD:-1.5-3.5");
arComponentCode.append("6L4");
arFound.append("Wall_Width:5.5_dD:-1.5-5.5");
arComponentCode.append("6L6");
arFound.append("Wall_Width:5.5_dD:-5.5-1.5");
arComponentCode.append("6L6");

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

if(_bOnElementDeleted){
	return;
}


//Make new sorted array
Beam arBmSort[0],arBmVert[0];
String strComponentName;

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
	assignToElementGroup(el,TRUE,0,'Z');
	if(arBmSort.length()==0){
		arBmSort.append(_Beam[b]);
	}
	else{
		double dDist=el.vecX().dotProduct(_Beam[b].ptCen()-el.ptOrg());
		int insert=0;
		for (int i=0; i<arBmSort.length(); i++){
			double dDist2=el.vecX().dotProduct(arBmSort[i].ptCen()-el.ptOrg());
			if(dDist2<=dDist)insert=i+1;
		}
		arBmSort.insertAt(insert,_Beam[b]);
	}
	if(_Beam[b].vecX().isParallelTo(el.vecX()))arBmVert.append(_Beam[b]);
}

if (!elFromBeams.bIsValid()) {
	reportNotice("\nNo element found from the beams in "+scriptName());
	return;
}
String str,strMode1,strMode2;
str=strMode1=strMode2="Wall_Width:" + elFromBeams.dBeamWidth() + "_dD:";
	
if(arBmVert.length()>0){
	str=str+"-1.5-LAD-1.5";
}
else{
	for (int i=0; i<arBmSort.length(); i++){
		String str2;str2.formatUnit(arBmSort[i].dD(elFromBeams.vecX()),2,1);
		str=str+ "-" + str2; 
		//reportMessage("\n"+ elFromBeams.vecX().dotProduct(arBmSort[i].ptCen()-elFromBeams.ptOrg()) + "-------" + str2);
	}
}

String arModule[0];
int nFind = arFound.find(str);
//found a match
if(nFind!=-1){
	for (int i=0; i<arBmSort.length(); i++){
		arModule.append(arComponentCode[nFind] + "_" + _Beam[0].handle());
	}
}
		
else{
	//will try to break it up to 2 modules
	for (int i=0; i<arBmSort.length(); i++){
		String arAllBrkMods[0];
		for (int j=0; j<arBmSort.length(); j++){
			String str2;str2.formatUnit(arBmSort[j].dD(elFromBeams.vecX()),2,1);
			if(j<=i) strMode1=strMode1+ "-" + str2; 
			else strMode2=strMode2+ "-" + str2; 
			//reportMessage("\n"+ elFromBeams.vecX().dotProduct(arBmSort[i].ptCen()-elFromBeams.ptOrg()));
		}
		int nFind1 = arFound.find(strMode1);
		int nFind2 = arFound.find(strMode2);
		if(nFind1!=-1 && nFind2!=-1){//Found 2 common Components
			for (int t=0; t<arBmSort.length(); t++){
				if(t<=i)arModule.append(arComponentCode[nFind1] + "_" + _Beam[0].handle()); 
				else arModule.append(arComponentCode[nFind2] + "_" + _Beam[0].handle()); 
			}
			break;
		}
		else{	
			strMode1=strMode2="Wall_Width:" + elFromBeams.dBeamWidth() + "_dD:";
		}
	}
	if(arModule.length()==0){
		for (int w=0; w<arBmSort.length(); w++){
			arModule.append("Not_Standard_"+_Beam[0].handle());
		}
	}
}



// add the panhand to all beams in the set
for (int b=0; b<_Beam.length(); b++) {
	_Beam[b].setPanhand(elFromBeams);
}

// add the module to all beams in the set
for (int b=0; b<_Beam.length(); b++) {
	String strNewModName=arModule[b];
	
	String strSection;
	if(_Beam[b].dW()<_Beam[b].dH())strSection=_Beam[b].dW()+"x"+_Beam[b].dH();
	else strSection=_Beam[b].dH()+"x"+_Beam[b].dW();
	
	int bIsPSL=FALSE;
	
	if(_Beam.length()==1)//See if it is PSL
	{
		String str1=_Beam[b].material() + "-" + _Beam[b].grade() ;str1.makeUpper();
		
	
		String arStr2[]={"PSL","LSL"};
		for(int s=0;s<arStr2.length();s++)
		{
			String str2=arStr2[s];
			if(str1.find(str2,0)>-1)
			{
				bIsPSL=TRUE;
				break;	
			}
		}
	}
	
	if(bIsPSL)arBmSort[b].setModule("PSL_"+ strSection + "_" + _Beam[b].handle());
		
	else arBmSort[b].setModule(arModule[b]);
	
	arBmSort[b].setBeamCode("MOD");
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
				if(bm.type()== _kSFSupportingBeam){
					if (nBeamType==_kSFBottomPlate) {
						bm.stretchDynamicTo(bmHit);
						break; // out of inner for loop, only stretch to one
					}
				}
				else{
					if (nBeamType==_kSFTopPlate || nBeamType==_kSFBottomPlate) {
						bm.stretchDynamicTo(bmHit);
						break; // out of inner for loop, only stretch to one
					}
				}
			}
		}
	}
	// bOnInsert
if (_bOnInsert){
	
	//showDialogOnce("_Default");
	PrEntity ssE("\nSelect a set of elements",Element());
			if (ssE.go())
			{
				Entity ents[0]; 
				ents = ssE.set(); 
				// turn the selected set into an array of elements
				for (int i=0; i<ents.length(); i++)
				{
					if (ents[i].bIsKindOf(Wall()))
					{
						_Element.append((Element) ents[i]);
					}
				}
			}
		}
	
	//INSERT GRADING
	TslInst tsl;
	String sScriptName ="TIS_DET_GRADING";

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		
	lstEnts[0] =elFromBeams;
	tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );


}


// for the generated beams check if they are intersecting with my own set of beams
if (bDeleteBeams && (_bOnElementConstructed || _bOnRecalc) ) {
//if(1){	
	Beam myBeams[0];
	for (int b=0; b<_Beam.length(); b++) myBeams.append(_Beam[b]);
	
	String arHandlesDeleted[0];
		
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
				arHandlesDeleted.append(bmIntersect.handle());
			}
		}
		
	}
	
	TslInst arTsl[]=elFromBeams.tslInst();
	
	for (int t=0; t<arTsl.length(); t++) {
		String strName=arTsl[t].scriptName();
		if(strName=="TIS_DET_NAILING" || strName=="TIS_DET_SHEATHING"){
			arTsl[t].setPtOrg(_PtW);
			reportMessage("\nRe-calculating Stapling TSL on Panel " + elFromBeams.number());
		}
		if(strName=="TIS_DET_SHEATHING"){
			arTsl[t].setPtOrg(_PtW);
			reportMessage("\nRe-calculating Nailing TSL on Panel " + elFromBeams.number());
		}
	}
}





















#End
#BeginThumbnail



















#End
