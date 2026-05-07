#Version 8
#BeginDescription
Version 3.5 Now fixes odd angles
Version 3.4 Has the property to not join headers
Version 3.3 Cleans out wall ends. Cleans out walls with angle connexions (ignors balk code A)
Version 3.2 Add real wall length to Description property (Randy)
Version 3.1 Add check if angle is = 180deg
Version 3.0 Sets wall angle connection to wall notes in OPM
Version 2.9 Change hsbID 18 and 24 to 114 for "H" Wall (EDube)
Verison 2.8 Sets beam type _kStud to beam types not in Hsb_BeamType list
Version 2.7 Set the size a bit smaller
Version 2.6 Smaller or equal
Version 2.5 Changed default Settings again
Version 2.4 Changed default Settings
Verison 2.3 Added Transom to header list
Version 2.2 Added Kings to Mods
Version 2.1 Bugfix
Verison 2.0 Goes away
Version 1.9 added a check
Version 1.8 Bugfix of deletion of bottom plate
Version 1.7 Will fix stacked opes
Version 1.6 Cleans up better and joins the sill plate
Version 1.5 Added a property to filter out flat 2x headers
Version 1.4 Added a Tolerence fro comparing 2 headers
Version 1.3 Changed name and revised cleanup
Version 1.2 Join like headers together
Verions 1.1 Adding check for King Studs
Version 1.0: Will check the end studs for interferences















































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 5
#KeyWords 
#BeginContents
Unit (1,"inch");
//eraseInstance();

double dTol=U(0.05);
String arYN[]={"Yes","No"};

PropString strHdrJoin(0,arYN,"Join header when possible");

PropDouble dDist(0,U(3),T("Look for Headers to join within this distance"));


PropInt nColor(0,5,T("New color for Joined Headers"));


PropString strFilter2x(1,arYN,T("Skip flat 2x headers"));



// bOnInsert
if (_bOnInsert){
	if( insertCycleCount()>1)eraseInstance();
	showDialogOnce("_Default");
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
	
	//PREPARE TO CLONING
	// declare tsl props 
	TslInst tsl;
	String sScriptName = scriptName();

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstPropDouble.append(dDist);
	lstPropInt.append(nColor);
	lstPropString.append(strFilter2x);
	
	for(int i=0; i<_Element.length();i++){
		lstEnts[0] = _Element[i];
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
	}
	eraseInstance();
	return;	
	
}//END if (_bOnInsert)


//	If There Is A Element Selected, Continue. Otherwise Quit
if (_Element.length() == 0){
	eraseInstance();return;
}			

//	Set Element And Element Co-Ordinate System
Element el = _Element[0];
ElementWall elW=(ElementWall)el;
Beam arBm[] = el.beam();
Opening arOpes[]=el.opening();

TslInst arTSL[]=el.tslInst();
for (int tsl=0; tsl<arTSL.length();tsl++){
	if(arTSL[tsl].scriptName() == _ThisInst.scriptName() && arTSL[tsl].handle()!=_ThisInst.handle()){
		eraseInstance();
		return;
	}
}

//Set current to element layer
assignToElementGroup(el,TRUE,0,'Z');

//Add wall anglke to entity notes
String strNotes="Unknown";

//declare doubles for angles
double dAngL=90,dAngR=90;

if(elW.bIsValid()){
	 //Get start and end segment
	 LineSeg lnS=elW.segStartOutline();
	 LineSeg lnE=elW.segEndOutline();
	 
	 //convert seg. to vector and normalize as vector
	 Vector3d vS(lnS.ptStart()-lnS.ptEnd());
	 vS.normalize();
	 Vector3d vE(lnE.ptStart()-lnE.ptEnd());
	 vE.normalize();
	 
	 double dTempLeft=vS.angleTo(-el.vecZ()),dTempRight=vE.angleTo(-el.vecZ());
	 
	 //change double if it has an angle
	 if(dTempLeft>0.01 && dTempLeft<179.9){
		  if(vS.angleTo(-el.vecZ())>90)
		   dAngL=(180-vS.angleTo(-el.vecZ()));
		  else dAngL=vS.angleTo(-el.vecZ());
	 }
	 if(dTempRight>0.01 && dTempRight<179.9){
		  if(vE.angleTo(-el.vecZ())>90)
		   dAngR=(180-vE.angleTo(-el.vecZ()));
		  else dAngR=vE.angleTo(-el.vecZ());
	 }
}

//create string and set to elementwall notes
strNotes=dAngL+" - " + dAngR;
el.setNotes(strNotes);



//if(_bOnInsert || _bOnElementConstructed){

//String of handle that have been deleted
String arHandlesDeleted[0];

//Bottom Plate Body
Body bdBtm;

//Creat an array of Headers to possibly be joined
Beam arHdrBot0[0];
//Beam arCrip[0];
for (int i=0; i<arBm.length();i++){
	if(strFilter2x == arYN[0]){
		if(arBm[i].type()==_kHeader && arBm[i].dD(el.vecY()) > U(0.6)) 	arHdrBot0.append(arBm[i]);
		if(arBm[i].type()==_kSill || arBm[i].type()== _kSFTransom) 	arHdrBot0.append(arBm[i]);
		
	}
	else{
		if(arBm[i].type()==_kHeader || arBm[i].type()==_kSill || arBm[i].type()== _kSFTransom) arHdrBot0.append(arBm[i]);
	}
	if(arBm[i].type()==_kSFBottomPlate)bdBtm+=arBm[i].realBody();
	
	String strType=arBm[i].name("type");
	if(strType.find("Hsb_beamType",0) > -1 )arBm[i].setType(_kStud);
	
	
	//Get beam code
	String strCode = arBm[i].beamCode();
	//It can be like this: String strCode = arBm[i].beamCode().token(0);
	String strCode0 = strCode.token(0);
	strCode0.makeUpper();
	//Modify STUD beam code
	if (strCode0 == "STUD"){
		arBm[i].setType(_kStud);
		arBm[i].setHsbId("114"); //114 = Stud
	}
	
}

//Sort Headers
for ( int i = arHdrBot0.length() -1; i >=0  ; i-- ) {		
	double d1=el.vecX().dotProduct(arHdrBot0[i].ptCen()-el.ptOrg());
	int iMax = i ;			
	for ( int j = 0; j	<= i  ; j++ ) {
		double d2=el.vecX().dotProduct(arHdrBot0[j].ptCen()-el.ptOrg());
		if ( d1 < d2 ) {
			d1=d2;
			iMax = j ;
		}
	}		
	arHdrBot0.swap(iMax, i ) ;
}



//Set Real panel length
Point3d arBtm[]=bdBtm.extremeVertices(el.vecX());
//declare my length
double dElLegt=abs(el.vecX().dotProduct(elW.ptStartOutline()-elW.ptEndOutline()));

if(arBtm.length()==2){
	dElLegt=el.vecX().dotProduct(arBtm[1]-arBtm[0]);
}
Wall w=(Wall)el;
if(w.bIsValid())w.setDescription(dElLegt);

///Fix Stacked openings
for (int i=0; i<arOpes.length();i++){
	Opening ope=arOpes[i];
	CoordSys csOpe=ope.coordSys();
	//PLine plOpeShape=ope.plShape();
	Point3d ptMidOpe=csOpe.ptOrg()+ope.width()/2*csOpe.vecX();
	double dDistToOrg=el.vecX().dotProduct(ptMidOpe-el.ptOrg());
	
	//These will be the 2 openings stacked
	Opening opeTop,opeBot;
	
	for (int j=0; j<arOpes.length();j++){
		Opening ope2=arOpes[j];
		
		if(ope.handle() != ope2.handle()){
			CoordSys csOpe2=ope2.coordSys();
			//PLine plOpeShape2=ope2.plShape();
			Point3d ptMidOpe2=csOpe2.ptOrg()+ope2.width()/2*csOpe2.vecX();
			
			double dDistToOrg2=el.vecX().dotProduct(ptMidOpe2-el.ptOrg());
			
			if(abs(dDistToOrg-dDistToOrg2)<U(1)){//They are at the same location
				if(el.vecY().dotProduct(ptMidOpe-el.ptOrg())>el.vecY().dotProduct(ptMidOpe2-el.ptOrg())){
					opeTop=ope;
					opeBot=ope2;
					//arOpes.removeAt(i);
					arOpes.removeAt(j);
					break;
				}
				else{
					opeTop=ope2;
					opeBot=ope;
					//arOpes.removeAt(i);
					arOpes.removeAt(j);
					break;
				}
			}
		}
	}
	if(opeTop.bIsValid() && opeBot.bIsValid()){
		PLine pl(opeTop.plShape().ptStart(),opeTop.plShape().ptMid());
		PLine pl2(opeBot.plShape().ptStart(),opeBot.plShape().ptMid());
		pl.vis(i+1);
		pl2.vis(i+1);
		opeTop.plShape().vis(i+1);
		opeBot.plShape().vis(i+1);
		//reportWarning("\nYes Sir");	
		
		//Points at Top and Bot of Opening
		Point3d arPtTop[0], arPtBot[0];
		
		//Find the bodys to find the module names
		Body bdTop(opeTop.plShape(),el.vecZ()*U(12),0);
		arPtTop.append(bdTop.extremeVertices(el.vecY()));
	
		Body bdBot(opeBot.plShape(),el.vecZ()*U(12),0);
		arPtBot.append(bdBot.extremeVertices(el.vecY()));
		
		bdTop.transformBy(el.vecY()*U(-2));
		bdBot.transformBy(el.vecY()*U(-2));
		
		arPtBot[1].vis(2);
		arPtTop[0].vis(1);
		double dSpaceBetweenOpes=el.vecY().dotProduct(arPtTop[0]-arPtBot[1]);
		int nNumberOfMidSills=(dSpaceBetweenOpes+U(0.01))/U(1.5);
		
		String strModTop, strModBot;
		Beam arBmModTop[0], arBmModBot[0];
		
		for (int b=0; b<arBm.length();b++){
			///int nTypesTop[]={ _kHeader, _kSFTransom};
			int nTypesBot[]={ _kSill};
			
			if(nTypesBot.find(arBm[b].type())>-1 && arBm[b].realBody().hasIntersection(bdTop) && strModTop.length()==0) strModTop=arBm[b].module();
			if(nTypesBot.find(arBm[b].type())>-1 && arBm[b].realBody().hasIntersection(bdBot) && strModBot.length()==0) strModBot=arBm[b].module();
			
			if(strModTop.length()>0 && strModBot.length()>0)break;
		
		}//Found the proper module names
		//Get the lumber per module
		for (int b=0; b<arBm.length();b++){
			if(arBm[b].module()==strModTop)arBmModTop.append(arBm[b]);
			if(arBm[b].module()==strModBot)arBmModBot.append(arBm[b]);
		}
		///////////////////////////////
		//Do top Scenario
		Beam arBmCripsTop[0],arBmKingsTop[0],arDeleteTop[0],arBmSillsTop[0];
		
		for (int t=0; t<arBmModTop.length();t++){
			arBmModTop[t].setModule(strModBot);
			//arBmModTop[t].setColor(i+1);
			//arBmModTop[t].realBody().vis(2);
			
			int nToRemove[]={  _kSFJackUnderOpening}; 
			//If there is not enough room, delete the Sills also
			if(nNumberOfMidSills==0)nToRemove.append(_kSill);
			else{
				//will need to copy down
			}
			if(nToRemove.find(arBmModTop[t].type())>-1)arDeleteTop.append(arBmModTop[t]);
			if(arBmModTop[t].type() == _kSFSupportingBeam)arBmCripsTop.append(arBmModTop[t]);
			if(arBmModTop[t].type() == _kKingStud )arBmKingsTop.append(arBmModTop[t]);
			if(arBmModTop[t].type() == _kSill )arBmSillsTop.append(arBmModTop[t]);
		}
		///////////////////////////////
		//Do Bottom Scenario
		Beam arHdrBot[0],arCripsBot[0],arDeleteBot[0],arKingsBot[0];
		//Header is good
		int nHdrGood=-1;
			
		for (int b=0; b<arBmModBot.length();b++){
			//arBmModBot[b].setColor(i+6);
			//arBmModBot[b].realBody().vis(1);
			
		int nToRemove[]={  _kSFSupportingBeam, _kSFJackOverOpening, _kSFTransom }; 
			
			//Group headers her to find if it fits or not
			if(arBmModBot[b].type()==_kHeader)arHdrBot.append(arBmModBot[b]);
			else if(arBmModBot[b].type()==_kSFSupportingBeam)arCripsBot.append(arBmModBot[b]);
			else if(arBmModBot[b].type()== _kKingStud)arKingsBot.append(arBmModBot[b]);
			else if(nToRemove.find(arBmModBot[b].type())>-1)arDeleteBot.append(arBmModBot[b]);
			
			if(arBmModBot[b].type()==_kHeader && nHdrGood==-1){
				if(arBmModBot[b].dD(el.vecY())<=dSpaceBetweenOpes)	nHdrGood=1;
				else{
					reportMessage("\nNo Room for a header assigned to the Bottom opening of Stacked openings Panel "+el.number());
					nHdrGood=0;
				}
			}
		}
		if(nHdrGood==0 || nHdrGood==-1){
			arDeleteBot.append(arCripsBot);
			arDeleteBot.append(arHdrBot);
			arDeleteBot.append(arKingsBot);
			
			if(arBmSillsTop.length()>0){
				double dMoveNewBm=U(1.5);
				for (int i=0; i<nNumberOfMidSills-1;i++){
					Beam bmNew=arBmSillsTop[0].dbCopy();
					bmNew.transformBy(el.vecY()*-1*dMoveNewBm);
					dMoveNewBm+=U(1.5);
				}
			}
				
		}
		if(nHdrGood==1){
			//arDeleteTop.append(arBmKingsTop);
			
			for (int h=0; h<arHdrBot.length();h++){
				double dMove=el.vecY().dotProduct(arHdrBot[h].ptCen()-arPtBot[1])- (arHdrBot[h].dD(el.vecY())/2);
				arHdrBot[h].transformBy(-el.vecY()*dMove);	
			}
			for (int c=0; c<arCripsBot.length();c++){
				arCripsBot[c].stretchDynamicTo(arHdrBot[0]);
			}
			arBmCripsTop.append(arBmKingsTop);
			for (int c=0; c<arBmCripsTop.length();c++){
				Cut ct(arPtBot[1]+arHdrBot[0].dD(el.vecY())*el.vecY(),-el.vecY());
				arBmCripsTop[c].addToolStatic(ct,1);
			}
		}
		
		arDeleteBot.append(arDeleteTop);
		for (int d=0; d<arDeleteBot.length();d++){
			arDeleteBot[d].dbErase();
		}
	}
}
	
	
Point3d arPtCenOfJoinedOpes[0];	

//Join Like Headers when they are range
String arModKeep[0],arModChange[0];
Point3d arPtMidOpes[0];
double arDistToOrg[0];

if(strHdrJoin==arYN[0]){		
	for (int e=0; e<arHdrBot0.length();e++){
		Point3d arPtBoth[0];
		Point3d ptAv;
		double dCurrentDist=dDist;
		if(arHdrBot0[e].type()==_kSill)dCurrentDist=U(1.52);
		
		Point3d arPts1[] = arHdrBot0[e].realBody().extremeVertices(el.vecX());
		arPtBoth.append(arPts1);
	
		
		Line ln1(arHdrBot0[e].ptCen(),arHdrBot0[e].vecX());
	
		for (int m=0; m<arHdrBot0.length();m++){
			if(arHdrBot0[e].module() == arHdrBot0[m].module())continue;
			if(arHdrBot0[e].handle() != arHdrBot0[m].handle()){
			
				Point3d arPts2[] = arHdrBot0[m].realBody().extremeVertices(el.vecX());
				arPtBoth.append(arPts2);
				
				if(arPts1.length()>0 && arPts2.length()>0){
					double dGap1=arHdrBot0[e].vecX().dotProduct(arPts2[0]-arPts1[1]);
					double dGap2=arHdrBot0[e].vecX().dotProduct(arPts2[1]-arPts1[0]);
					
					if(dGap1<dGap2){
						Point3d ptArray[0];
						ptArray.append(arPts1[0]);
						ptArray.append(arPts2[1]);
						ptAv.setToAverage(ptArray);
					}
				//reportWarning("\nGap1: " + dGap1 + "\nGap2: " +dGap2 + "\ndCurrentDist: " +dCurrentDist);
					Plane pn2(arHdrBot0[m].ptCen(),arHdrBot0[m].vecX());
					Point3d ptInt=ln1.intersect(pn2,0);
					
					
					double d1=abs(ptInt.X() - arHdrBot0[m].ptCen().X())+U(0.0001);
					double d2=abs(ptInt.Y() - arHdrBot0[m].ptCen().Y())+U(0.0001);
					double d3=abs(ptInt.Z() - arHdrBot0[m].ptCen().Z())+U(0.0001);
					double d4=abs(arHdrBot0[e].dW() - arHdrBot0[m].dW())+U(0.0001);
					double d5=abs(arHdrBot0[e].dH() - arHdrBot0[m].dH()) +U(0.0001);
				
					if(dGap1<=dCurrentDist || dGap2<=dCurrentDist){
						if(abs(ptInt.X() - arHdrBot0[m].ptCen().X()) < dTol &&
							abs(ptInt.Y() - arHdrBot0[m].ptCen().Y()) < dTol &&
							abs(ptInt.Z() - arHdrBot0[m].ptCen().Z()) < dTol && 
							abs(arHdrBot0[e].dW() - arHdrBot0[m].dW()) < dTol &&
							abs(arHdrBot0[e].dH() - arHdrBot0[m].dH()) < dTol){
								arModKeep.append(arHdrBot0[e].module());
								arModChange.append(arHdrBot0[m].module());
								arHdrBot0[e].setColor(nColor);
								arHdrBot0[m].setColor(nColor);
								arHdrBot0[e].dbJoin(arHdrBot0[m]);
								
								Point3d ptToAdd=arHdrBot0[e].ptCen();
								int nAdd=1;
								for (int d=0; d<arDistToOrg.length();d++){
									double dd=abs(el.vecX().dotProduct(ptToAdd-el.ptOrg()));
									if(abs(arDistToOrg[d]-dd)<U(3)){
										nAdd=0;
										break;
									}
								}
								if(nAdd==1){
									arPtMidOpes.append(ptToAdd);
									arDistToOrg.append(el.vecX().dotProduct(ptToAdd-el.ptOrg()));
								}
						}
					}
				}
			}
		}
	}
}


//Headers have been joined, we now start again to clean up construction.
//Creat an array of beams to split

Beam arBm2[] = el.beam();
Opening arOpe2[] = el.opening();

Beam arBmEnds[0];
Beam arBmMods[0];
Beam arBmCrips[0];
Beam arBmKings[0];
Beam arHdr[0];
Beam arBmModsAll[0];
Beam arBmJackOver[0];
Beam arBmJackUnder[0];

for (int i=0; i<arBm2.length();i++){
	//Change Module name if needed
	int nMod = arModChange.find(arBm2[i].module());
	if(nMod > -1){
		 arBm2[i].setModule(arModKeep[nMod]);
	}
	
	if(arBm2[i].type()==_kSFStudLeft || arBm2[i].type()==_kSFStudRight){	
		arBmEnds.append(arBm2[i]);
	}
	else if(arBm2[i].type()==_kKingStud) arBmKings.append(arBm2[i]);
	else if(arBm2[i].type()== _kSFSupportingBeam ) arBmCrips.append(arBm2[i]);
	else if(arBm2[i].module() != "" &&  !arBm2[i].vecX().isParallelTo(el.vecX())) arBmMods.append(arBm2[i]);
	
	if(arBm2[i].type()==_kHeader) arHdr.append(arBm2[i]);
	if(arBm2[i].type()== _kSFJackOverOpening ) arBmJackOver.append(arBm2[i]);
	if(arBm2[i].type()== _kSFJackUnderOpening ) arBmJackUnder.append(arBm2[i]);
}


//Mods to Opes
arBmModsAll.append(arBmKings);
arBmModsAll.append(arBmCrips);
arBmModsAll.append(arBmJackOver);
arBmModsAll.append(arBmJackUnder);

/*
for (int i=0; i<arPtMidOpes.length();i++){
	int nJU=0;
	int nJD=0;
	
	for (int e=0; e<arBmModsAll.length();e++){
		if(abs(el.vecX().dotProduct(arPtMidOpes[i]-arBmModsAll[e].ptCen()))<U(2.75)){
			if(arBmModsAll[e].type()==_kSFJackOverOpening && nJU==0){
				arBmModsAll[e].setColor(5);
				arBmModsAll[e].transformBy((el.vecX().dotProduct(arBmModsAll[e].ptCen()-arPtMidOpes[i])-U(0.75))*-el.vecX());
				Beam bmNew=arBmModsAll[e].dbCopy();
				bmNew.transformBy(U(1.5)*-el.vecX());
				nJU=1;
			}
			else if(arBmModsAll[e].type()==_kSFJackUnderOpening && nJD==0){
				arBmModsAll[e].setColor(5);
				arBmModsAll[e].transformBy((el.vecX().dotProduct(arBmModsAll[e].ptCen()-arPtMidOpes[i])-U(0.75))*-el.vecX());
				Beam bmNew=arBmModsAll[e].dbCopy();
				bmNew.transformBy(U(1.5)*-el.vecX());
				nJD=1;
			}
			else{
				arBmModsAll[e].dbErase();
			}
		}
	}
}

*/

//Clean out beams in opes
///Fix Stacked openings
for (int i=0; i<arOpe2.length();i++){
	PlaneProfile ppOpe(arOpe2[i].plShape());
	ppOpe.shrink(U(0.5));
	PLine arPl[]=ppOpe.allRings();
	if(arPl.length()>0){
		Body bd(arPl[0],el.vecZ()*U(12),0);
	
		for (int j=0; j<arBm2.length();j++){
			if(arBm2[j].realBody().hasIntersection(bd) && arBm2[j].vecX().isParallelTo(el.vecY()))arBm2[j].dbErase();
		}
	}
}

//Center of new joined openings to Jacks
for (int e=0; e<arPtMidOpes.length();e++){
String strIdsNotToErase[]={"214","99","105"};
	
	Point3d pt = arPtMidOpes[e];
	Body bd(pt+el.vecY()*U(200),pt-el.vecY()*U(200),U(6));
	for (int m=0; m<arBmJackOver.length();m++){
		if(arBmJackOver[m].realBody().hasIntersection(bd) && strIdsNotToErase.find(arBmJackOver[m].hsbId())==-1)arBmJackOver[m].dbErase();
	}
	for (int m=0; m<arBmJackUnder.length();m++){
		if(arBmJackUnder[m].realBody().hasIntersection(bd) && strIdsNotToErase.find(arBmJackUnder[m].hsbId())==-1)arBmJackUnder[m].dbErase();
	}
}


///Crips to Kings
for (int e=0; e<arBmCrips.length();e++){
	Beam bmKeep=arBmCrips[e];
	for (int m=0; m<arBmKings.length();m++){
		Beam bmDelete=arBmKings[m];
		if(bmDelete.realBody().hasIntersection(bmKeep.realBody())){
			arHandlesDeleted.append(bmDelete.handle());
			bmDelete.dbErase();
			arBmKings.removeAt(m);
		}
	}
}

///Kings to Kings
for (int e=0; e<arBmKings.length();e++){
	Beam bmKeep=arBmKings[e];
	for (int m=0; m<arBmKings.length();m++){
		Beam bmDelete=arBmKings[m];
		if(bmDelete.realBody().hasIntersection(bmKeep.realBody()) && bmDelete.handle() != bmKeep.handle()){
			arHandlesDeleted.append(bmDelete.handle());
			bmDelete.dbErase();
			arBmKings.removeAt(m);
		}
	}
}

///Kings to end studs
for (int e=0; e<arBmKings.length();e++){
	Beam bmKeep=arBmKings[e];
	for (int m=0; m<arBmEnds.length();m++){
		Beam bmDelete=arBmEnds[m];
		if(bmDelete.realBody().hasIntersection(bmKeep.realBody())){
			arHandlesDeleted.append(bmDelete.handle());
			bmDelete.dbErase();
		}
	}
}

///Kings to Mods
for (int e=0; e<arBmKings.length();e++){
	Beam bmKeep=arBmKings[e];
	for (int m=0; m<arBmMods.length();m++){
		Beam bmDelete=arBmMods[m];
		if(bmDelete.realBody().hasIntersection(bmKeep.realBody())){
			arHandlesDeleted.append(bmDelete.handle());
			bmDelete.dbErase();
		}
	}
}



//Handles atready modified
String arHandlesKings[0];

///Kings to Headers
for (int e=0; e<arHdr.length();e++){
	Beam bmKeep=arHdr[e];bmKeep.realBody().vis(7);
	for (int m=0; m<arBmKings.length();m++){
		Beam bmDelete=arBmKings[m];bmDelete.realBody().vis(2);
		if(bmDelete.realBody().hasIntersection(bmKeep.realBody()) && arHandlesKings.find(bmDelete.handle())==-1){
			Point3d arExtrem[]=bmDelete.realBody().extremeVertices(bmDelete.vecX());
			Plane pn(bmKeep.ptCen(),el.vecZ());
			arExtrem=pn.projectPoints(arExtrem);
			
			int nInPlane=0;
			PlaneProfile pp=bmKeep.realBody().getSlice(pn);
			pp.shrink(U(-0.25));pp.vis(1);
			
			//look to see if King must be split or stretched
			for (int p=0; p<arExtrem.length();p++){
				int n=pp.pointInProfile(arExtrem[p]);
				if(n != 1)nInPlane=1;
			}
			
			//Only need to stretch the beam
			if(nInPlane == 1){
				bmDelete.stretchDynamicTo(bmKeep);
				arHandlesKings.append(bmDelete.handle());
			}
			
			//Must split
			else{
				Point3d ptSplit=bmKeep.ptCen();// - el.vecY()*bmKeep.dD(el.vecY())/2;
				
				if(bmDelete.vecX().dotProduct(ptSplit-arExtrem[0]) * bmDelete.vecX().dotProduct(ptSplit-arExtrem[1])){
					Beam bmNew=bmDelete.dbSplit(ptSplit,ptSplit);
					bmDelete.stretchDynamicTo(bmKeep);
					bmNew.stretchDynamicTo(bmKeep);
					arHandlesKings.append(bmDelete.handle());
					arHandlesKings.append(bmNew.handle());
				}
			}
		}
	}
}

//Check angle on ends to see if lumber is sticking out
//do start
LineSeg lnSStart=elW.segStartOutline();
Vector3d vStartSeg(lnSStart.ptStart()-lnSStart.ptEnd());
vStartSeg.normalize();
Vector3d vSE(elW.ptEndOutline()-elW.ptStartOutline());
vSE.normalize();
vSE.vis(lnSStart.ptStart(),3);
String arEndIds[]={"18","24","114"};

if(abs(vStartSeg.angleTo(el.vecX())-90)>U(0.125)){
	Vector3d vOff=vStartSeg.crossProduct(el.vecY());
	Point3d ptCut=elW.ptStartOutline();
	
	if(vOff.dotProduct(elW.ptStartOutline()-elW.ptEndOutline())<0)vOff=-vOff;
	//vOff.vis(elW.ptStartOutline(),7);
	
	Point3d arPtEnds[]={lnSStart.ptStart(),lnSStart.ptEnd()};
	arPtEnds=Line(lnSStart.ptStart(),-vSE).orderPoints(arPtEnds);
	
	Body bdOut(ptCut,vStartSeg,vOff,el.vecY(),U(24),U(12),U(600),0,1,0);
	Body bdStudArea(arPtEnds[0],el.vecX(),el.vecZ(),el.vecY(),U(3),U(18),U(300),0,0,1);
	
	Beam arBm[]=el.beam();
	
	Beam bmEnd;
	int bHasEndCandidat=FALSE;
	int bHasModule=FALSE;
	
	for (int f=0; f<arBm.length();f++){
		Cut ct(ptCut,vOff);
		
		if(arBm[f].vecX().isParallelTo(el.vecY())){
			
			if(arBm[f].realBody().hasIntersection(bdOut) && !bHasEndCandidat && arEndIds.find(arBm[f].hsbId())>-1){
				bmEnd=arBm[f];
				bHasEndCandidat=TRUE;
			}
			else if(arBm[f].realBody().hasIntersection(bdStudArea)){
				if(arBm[f].module().length()>2)bHasModule=TRUE;
				else arBm[f].dbErase();
			}
		}
		else if(arBm[f].realBody().hasIntersection(bdOut) && vOff.dotProduct(ptCut-arBm[f].ptCen()) > U(-0.25)){
			arBm[f].addToolStatic(ct);
		}
	}
	
	//Move stud if needed
	if(bHasEndCandidat){
		if(bHasModule)bmEnd.dbErase();
		else{
			arPtEnds[0].transformBy(vSE*bmEnd.dD(vSE)/2);
			double dMove=vSE.dotProduct(bmEnd.ptCen()-arPtEnds[0]);
			bmEnd.transformBy(-vSE*dMove);
		}
	}
}
else{
	Vector3d vOff=vStartSeg.crossProduct(el.vecY());
	Point3d ptCut=elW.ptStartOutline();
	
	if(vOff.dotProduct(elW.ptStartOutline()-elW.ptEndOutline())<0)vOff=-vOff;
	
	Body bdOut(ptCut,vStartSeg,vOff,el.vecY(),U(24),U(12),U(600),0,1,0);
	bdOut.transformBy(vOff*U(0.25));
	Beam arBm[]=el.beam();
	
	for (int f=0; f<arBm.length();f++)if(arBm[f].realBody().hasIntersection(bdOut) && arBm[f].vecX().isParallelTo(el.vecY())) arBm[f].dbErase();
		
}



LineSeg lnSEnd=elW.segEndOutline();
Vector3d vEndSeg(lnSEnd.ptStart()-lnSEnd.ptEnd());
vEndSeg.normalize();
vSE=-vSE;
if(abs(vEndSeg.angleTo(el.vecX())-90)>U(0.125)){
	Vector3d vOff=vEndSeg.crossProduct(el.vecY());
	Point3d ptCut=elW.ptEndOutline();
	
	Point3d arPtEnds[]={lnSEnd.ptStart(),lnSEnd.ptEnd()};
	arPtEnds=Line(lnSEnd.ptStart(),-vSE).orderPoints(arPtEnds);
	
	if(vOff.dotProduct(elW.ptEndOutline()-elW.ptStartOutline())<0)vOff=-vOff;
	
	Body bdOut(ptCut,vEndSeg,vOff,el.vecY(),U(24),U(12),U(600),0,1,0);
	Body bdStudArea(arPtEnds[0],el.vecX(),el.vecZ(),el.vecY(),U(3),U(18),U(300),0,0,1);
	
	Beam arBm[]=el.beam();
	
	Beam bmEnd;
	int bHasEndCandidat=FALSE;
	int bHasModule=FALSE;
	
	for (int f=0; f<arBm.length();f++){
		Cut ct(ptCut,vOff);
		
		if(arBm[f].vecX().isParallelTo(el.vecY())){
			
			if(arBm[f].realBody().hasIntersection(bdOut) && !bHasEndCandidat && arEndIds.find(arBm[f].hsbId())>-1){
				bmEnd=arBm[f];
				bHasEndCandidat=TRUE;
			}
			else if(arBm[f].realBody().hasIntersection(bdStudArea)){
				if(arBm[f].module().length()>2)bHasModule=TRUE;
				else arBm[f].dbErase();
			}
		}
		else if(arBm[f].realBody().hasIntersection(bdOut) && vOff.dotProduct(ptCut-arBm[f].ptCen()) > U(-0.25)){
			arBm[f].addToolStatic(ct);
		}
	}
	
	//Move stud if needed
	if(bHasEndCandidat){
		if(bHasModule)bmEnd.dbErase();
		else{
			arPtEnds[0].transformBy(vSE*bmEnd.dD(vSE)/2);
			double dMove=vSE.dotProduct(bmEnd.ptCen()-arPtEnds[0]);
			bmEnd.transformBy(-vSE*dMove);
		}
	}
}
else{
	Vector3d vOff=vEndSeg.crossProduct(el.vecY());
	Point3d ptCut=elW.ptEndOutline();
	
	if(vOff.dotProduct(elW.ptEndOutline()-elW.ptStartOutline())<0)vOff=-vOff;

	Body bdOut(ptCut,vEndSeg,vOff,el.vecY(),U(24),U(12),U(600),0,1,0);
	bdOut.transformBy(vOff*U(0.25));
	Beam arBm[]=el.beam();
	
	for (int f=0; f<arBm.length();f++)if(arBm[f].realBody().hasIntersection(bdOut) && arBm[f].vecX().isParallelTo(el.vecY())) arBm[f].dbErase();
	
}




PLine pl;
pl.addVertex(el.ptOrg());
pl.addVertex(el.ptOrg()+U(1.5)*el.vecY());

Display dp(7);
dp.draw(pl);

_Pt0=el.ptOrg();
eraseInstance();


























#End
#BeginThumbnail




























#End
