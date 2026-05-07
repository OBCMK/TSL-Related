#Version 8
#BeginDescription
Version 2.45:RL:Jan 26 2010: Will not recalc when contsruction is deleted
Version 2.44 Work Around Added for Wall Copy Bug
Version 2.43 Revise for PSL's
Version 2.42 Bugfix for header nailing
Version 2.41 Edited cripple search to be nailed
Version 2.4 Passes nails properly for top cripples
Version 2.3 Look for a minimum header size for top of ope to be nailed
Version 2.2 Added brace for the top of an opening
Version 2.1 Removed the size for lager members. Will now catch all no matter what
Version 2.0 Added verification for larger memebers. I think Randy is better than Patrick!!!
v1.9 deletes existing tsl - patrick is better than randy
Applies nailing at T connections between studs and top&bottom plates (applies the 16' rule based on the "Minimal distance between nailing" property)

v1.8: 27-Sep-2007: David Rueda (dr@hsb-cad.com): Bugfix
v1.7: 13-Ago-2007: David Rueda (dr@hsb-cad.com): Special situation considered: only header present but not in contact to top plate
v1.6: 06-Ago-2007: David Rueda (dr@hsb-cad.com)
v1.5: Randy Laplante (rl@hsb-cad.com): Bugfix on the point output to dxa file.
v1.4: 18-Jun-2007: Randy Laplante (rl@hsb-cad.com): DXA Nailing output is now in mm
v1.3: 01-Jun-2007: Randy Laplante (rl@hsb-cad.com): DXA Features added
v1.2: 01-Jun-2007: David Rueda (dr@hsb-cad.com): DXA Features added
v1.1: 23-Mar-2007: David Rueda (dr@hsb-cad.com): Properties added:
          - PropDouble dMin(0,U(444.5,17.5),"Minimal distance between nailing");
          - PropDouble dRadius(1,U(8.89,.35),"Nail radius");
          - PropDouble dLength(2,U(88.9,3.5),"Nail length");
v1.0: 21-Mar-2007: David Rueda (dr@hsb-cad.com) 
*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 ECUADOR

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************

































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 45
#KeyWords 
#BeginContents
//Units
U(1,"inch");
//Tolerance
double dTolerance=U(.3);

//Properties
PropDouble dMin(0,U(444.5,17.5),"Minimal distance between nailing");
PropDouble dRadius(1,U(8.89,.35),"Nail radius");
PropDouble dLength(2,U(88.9,3.5),"Nail length");

if(_bOnInsert){

	Element el= getElement(T("Select wall"));
	if(el.bIsKindOf(Wall())){
		_Element.append(el);
	}
	
	if(_Element.length()==0){
		eraseInstance();
		return;
	}
	
	showDialogOnce("_Default");	
	return;
	
}//END _bOnInsert

//Checking element selected
if(_Element.length()==0){
	eraseInstance();
	return;
}

if(_bOnElementDeleted){
	//nothing needs to be done
	return;
}

Element el=_Element0;

TslInst tslElAll[] = el.tslInstAttached();

for ( int i = 0; i < tslElAll.length(); i++){
		if ( tslElAll[i].scriptName() == _ThisInst.scriptName() && tslElAll[i].handle() != _ThisInst.handle() ){
		//reportMessage(T("\n")+ T("Element ")+ el.number()+T(" has already inserted the ")+_ThisInst.scriptName()+" tsl");
		// tslElAll[i].dbErase();
		//eraseInstance();
		//return;
		Element elTsl=tslElAll[i].element();
		String strEl;
		
		if(elTsl.bIsValid())strEl=elTsl.number();
		
		if(strEl==el.number()){
			eraseInstance();
			return;
		}
	}
}

assignToElementGroup(el,0,TRUE,'Z');
setDependencyOnEntity(el);
exportWithElementDxa(el);

CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();
_Pt0=csEl.ptOrg();
Wall wall=(Wall)el;
double dWallHeight=wall.baseHeight();
Beam bmAll[]=el.beam();
Beam bmVertical[]=vx.filterBeamsPerpendicularSort(bmAll);
Beam bmHorizontal[]=vy.filterBeamsPerpendicularSort(bmAll);
Beam bmHeaders[0];
Beam bmCripples[0];
Beam bmJacksUnderOp[0];
Beam bmSillsOnBtm[0];
//Searching top&bottom plates
Beam bmTop, bmBottom;
int bTopFound, bBottomFound;
double dTop=0;
double dBtm=U(20000,800);
Point3d ptTopPositions[0], ptBottomPositions[0];

for(int b=0;b<bmHorizontal.length();b++){
	Beam bm=bmHorizontal[b];
	//Top plate search
	if(bm.ptCen().Z()>dTop){
		dTop=bm.ptCen().Z();
		if(bm.type()==_kSFTopPlate&&!bTopFound){
			bmTop=bm;
			bTopFound=TRUE;
		}
	}
	//Bottom plate search
	if(bm.ptCen().Z()<dBtm){
		dBtm=bm.ptCen().Z();
		if(bm.type()==_kSFBottomPlate&&!bBottomFound){
			bmBottom=bm;
			bBottomFound=TRUE;
		}
	}
	if(bm.type()==_kHeader || bm.type()==_kBrace){
		if(bm.dD(el.vecY())>U(2.5))		bmHeaders.append(bm);																																		
	}	
}	

//Getting bottom and top nailing points
Point3d ptTop=bmTop.ptCen()+vy*bmTop.dD(vy)*.5-vz*bmTop.envelopeBody().lengthInDirection(vz)*.5;
Line lnTop(ptTop,vx);
Point3d ptBottom=bmBottom.ptCen()-vy*bmBottom.dD(vy)*.5-vz*bmBottom.envelopeBody().lengthInDirection(vz)*.5;
Line lnBtm(ptBottom,vx);
Point3d ptTopL=bmTop.ptCen()-vx*bmTop.realBody().lengthInDirection(vx)*.5;
Point3d ptTopR=bmTop.ptCen()+vx*bmTop.realBody().lengthInDirection(vx)*.5;

Point3d ptTopNailing[0],ptBottomNailing[0],ptAllNailingOnTop[0];
for(int i=0;i<bmVertical.length();i++){
	Beam bm=bmVertical[i];
	
	String arIdsExlud[]={"88","90"};
		
	if(bm.type()==_kSFJackOverOpening || bm.type()==_kSFJackUnderOpening && arIdsExlud.find(bm.hsbId())==-1){
		bmCripples.append(bm);
		if(bm.type()==_kSFJackUnderOpening){
			bmJacksUnderOp.append(bm);	
		}
	}
																																	bm.realBody().vis(2);		
	Point3d ptTopV=bm.ptCen()+vy*bm.realBody().lengthInDirection(vy)*.5;
	Point3d ptBottomV=bm.ptCen()-vy*bm.realBody().lengthInDirection(vy)*.5;

	//Get direction to place nailing on beam
	double dElW=el.dBeamWidth();
	double dBmH=bm.dD(vx);
	double dBmW=bm.dD(vz);
	Vector3d vNail=bm.vecD(vz);
	if((dElW-dBmW)>U(.25)){//if(dBmH>dBmW){
		double dTmp=dBmH;
		dBmH=dBmW;
		dBmW=dTmp;
		vNail=bm.vecD(vx);
	}
	
	ptTopV+=-vNail*dBmW*.5;ptTopV.vis();
	ptBottomV+=-vNail*dBmW*.5;

	//Getting nailing points
	double dOffset;
	//////////////////////////////////////////////////////////////////////// Top Plate //////////////////////////////////////////////////////////////////////// 
	//Filetring beams 
	if( vy.dotProduct(bmTop.ptCen()-ptTopV)<=bmTop.dD(vy)*.5+dTolerance // Beam is in contact with top plate along vy
	&& vx.dotProduct(ptTopV-ptTopL)>0 && vx.dotProduct(ptTopR-ptTopV)>0 
	|| bm.type()==_kSFJackOverOpening ){ // beam is in contact with top  plate along vx
	
		if(arIdsExlud.find(bm.hsbId())>-1)continue;
		double dUp=vy.dotProduct(bmTop.ptCen()-ptTopV)-bmTop.dD(vy)*.5;
		if(dUp>U(0.01))ptTopV+=vy*dUp;
		ptAllNailingOnTop.append(ptTopV);// For checking 16 in rule on headers
		ptTopV+=vy*(bmTop.envelopeBody().lengthInDirection(vy));//+dTolerance);
		if(abs(dBmW-U(3.5))<=dTolerance){//Is a 2x4 beam
			dOffset=dBmW/3; 
			//First depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset);
			//Second depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset*2);
		}
		else if(abs(dBmW-U(5.5))<=dTolerance){//Is a 2x6 beam
			dOffset=dBmW/4; 
			//First depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset);
			//Second depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset*2);
			//Third depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset*3);
		}
		else if(dBmW<U(5.5)){//Others small
			dOffset=dBmW/3; 
			//First depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset);
			//Second depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset*2);
			//Third depth realigning
			//ptTopNailing.append(ptTopV+vNail*dOffset*3);
		}
		else{//Others large
			dOffset=dBmW/4; 
			//First depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset);
			//Second depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset*2);
			//Third depth realigning
			ptTopNailing.append(ptTopV+vNail*dOffset*3);
		}
	}
	//////////////////////////////////////////////////////////////////////// Bottom Plate //////////////////////////////////////////////////////////////////////// 
	//Filetring beams
	if( vy.dotProduct(ptBottomV-bmBottom.ptCen())<=bmBottom.dD(vy)*.5+dTolerance // Beam is in contact with bottom plate along vy
	&& vx.dotProduct(ptBottomV-ptTopL)>0 && vx.dotProduct(ptTopR-ptBottomV)>0 ){ // beam is in contact with bottom plate along vx
		ptBottomV-=vy*(bmTop.envelopeBody().lengthInDirection(vy)+dTolerance);
		if(abs(dBmW-U(3.5))<dTolerance){//Is a 2x4 beam
			dOffset=dBmW/3; 
			//First depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset);
			//Second depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset*2);
			
		}
		else if(abs(dBmW-U(5.5))<dTolerance){//Is a 2x6 beam
			dOffset=dBmW/4; 
			//First depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset);
			//Second depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset*2);
			//Third depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset*3);
		}
		else if(dBmW<U(5.5)){//Others small
			dOffset=dBmW/3; 
			//First depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset);
			//Second depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset*2);
			//Third depth realigning
			//ptBottomNailing.append(ptBottomV+vNail*dOffset*3);
		}
		else{//Others large
			dOffset=dBmW/4; 
			//First depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset);
			//Second depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset*2);
			//Third depth realigning
			ptBottomNailing.append(ptBottomV+vNail*dOffset*3);
		}
	}	
}

//Collecting headers
Beam arBmHeaders[0];
Point3d ptBottomOnTop=bmTop.ptCen()-vy*bmTop.dD(vy)*.5;
for(int h=0; h<bmHeaders.length();h++){
	Beam bm = bmHeaders[h];
	Point3d ptPointOnHeaderTop=bm.ptCen()+vy*bm.dD(vy)*.5;
	if(abs(vy.dotProduct(ptPointOnHeaderTop-ptBottomOnTop))<=dTolerance){// Header is in contact with top plate	
		arBmHeaders.append(bm);
	}
}
	
//Adding nailing in top plate aligned to cripples 
Point3d ptCripples[0];
for(int b=0; b<bmCripples.length();b++){
	Beam bm=bmCripples[b];
	ptCripples.append(bm.ptCen());
}

//Sorting && eliminate duplicateds
ptCripples=lnTop.projectPoints(ptCripples);
ptCripples=lnTop.orderPoints(ptCripples);

for(int p=0;p<ptCripples.length();p++){
	Point3d ptTmp=ptCripples[p];
	for(int k=0;k<arBmHeaders.length();k++){
		Beam bmHeader=arBmHeaders[k];
		Body bdHeaderToNail=bmHeader.envelopeBody();
		Point3d ptBmLeft = bdHeaderToNail.ptCen() - vx * .5 * bdHeaderToNail.lengthInDirection(vx);
		Point3d ptBmRight = bdHeaderToNail.ptCen() + vx * .5 * bdHeaderToNail.lengthInDirection(vx);
		Point3d ptTopV=ptTmp;
		if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptTopV-csEl.ptOrg())&&vx.dotProduct(ptTopV-csEl.ptOrg())<vx.dotProduct(ptBmRight-csEl.ptOrg())){//ptTopV is on header
			double dOffset;
			ptAllNailingOnTop.append(ptTmp);// For checking 16 in rule on headers
			if(abs(el.dBeamWidth()-U(88.9,3.5))<dTolerance){//Is a 2x4 wall
				dOffset=el.dBeamWidth()/3; 
				//First depth realigning
				ptTopNailing.append(ptTmp+vz*dOffset);
				//Second depth realigning
				ptTopNailing.append(ptTmp+vz*dOffset*2);
			}
			else if(abs(el.dBeamWidth()-U(139.7,5.5))<dTolerance){//Is a 2x4 wall
				dOffset=el.dBeamWidth()/4; 
				//First depth realigning
				ptTopNailing.append(ptTmp+vz*dOffset);
				//Second depth realigning
				ptTopNailing.append(ptTmp+vz*dOffset*2);
				//Third depth realigning
				ptTopNailing.append(ptTmp+vz*dOffset*3);
			}	
		}
	}
}
	
//Adding nailing in sills placed over bottom plate
//Searching all sills
double dBtmBmH=bmBottom.envelopeBody().lengthInDirection(vy);
for(int b=0;b<bmHorizontal.length();b++){		
	Beam bm=bmHorizontal[b];
	double dBmH=bm.envelopeBody().lengthInDirection(vy);
	double dMinDist=dBtmBmH*.5+dBmH*.5+dTolerance;
	if(vy.dotProduct(bm.ptCen()-bmBottom.ptCen())<dMinDist && bm.type() != _kSFBottomPlate ){
		bmSillsOnBtm.append(bm);
	}		
}
Point3d ptJacksUnderOp[0];
for(int b=0; b<bmSillsOnBtm.length(); b++){
	Beam bmSill=bmSillsOnBtm[b];
	Point3d ptSillL=bmSill.ptCen()-vx*bmSill.realBody().lengthInDirection(vx)*.5;
	Point3d ptSillR=bmSill.ptCen()+vx*bmSill.realBody().lengthInDirection(vx)*.5;
																															bmSill.envelopeBody().vis(b+1);		
	for(int j=0; j<bmJacksUnderOp.length();j++){
		Beam bmJackUnder=bmJacksUnderOp[j];
		Point3d ptBtmOnJack=bmJackUnder.ptCen()-vy*bmJackUnder.realBody().lengthInDirection(vy)*.5;
																																	ptBtmOnJack.vis();
		//Filetring beams 
		if( vy.dotProduct(bmSill.ptCen()-ptBtmOnJack)<=bmSill.dD(vy)*.5+dTolerance // Beam is in contact with bottom plate along vy
		&& vx.dotProduct(ptBtmOnJack-ptSillL)>0 && vx.dotProduct(ptSillR-ptBtmOnJack)>0 ){ // beam is in contact with bottom plate along vx
			ptJacksUnderOp.append(bmJackUnder.ptCen());
		}
	}	
}
//Sorting && eliminate duplicateds
ptJacksUnderOp=lnBtm.projectPoints(ptJacksUnderOp);
ptJacksUnderOp=lnBtm.orderPoints(ptJacksUnderOp);

for(int p=0;p<ptJacksUnderOp.length();p++){
	Point3d ptTmp=ptJacksUnderOp[p];
	double dOffset;
	if(abs(el.dBeamWidth()-U(88.9,3.5))<dTolerance){//Is a 2x4 wall
		dOffset=el.dBeamWidth()/3;
		//First depth realigning
		ptBottomNailing.append(ptTmp+vz*dOffset);
		//Second depth realigning
		ptBottomNailing.append(ptTmp+vz*dOffset*2);
	}
	else if(abs(el.dBeamWidth()-U(139.7,5.5))<dTolerance){//Is a 2x4 wall
		dOffset=el.dBeamWidth()/4; 
		//First depth realigning
		ptBottomNailing.append(ptTmp+vz*dOffset);
		//Second depth realigning
		ptBottomNailing.append(ptTmp+vz*dOffset*2);
		//Third depth realigning
		ptBottomNailing.append(ptTmp+vz*dOffset*3);
	}	
}	

																					
// 16 in Rule for headers
ptAllNailingOnTop=lnTop.projectPoints(ptAllNailingOnTop);// Contains all nailing projections on top plate
ptAllNailingOnTop=lnTop.orderPoints(ptAllNailingOnTop);
//Point3d ptNailingFor16inRule[]=lnTop.orderPoints(ptAllNailingOnTop);
for(int i=0; i<ptAllNailingOnTop.length()-1;i++){
	Point3d pt1=ptAllNailingOnTop[i];
	Point3d pt2=ptAllNailingOnTop[i+1];
	if(vx.dotProduct(pt2-pt1)>dMin+dTolerance){ // not acomplishing 16" rule
		for(int k=0;k<arBmHeaders.length();k++){
			Beam bmHeader=arBmHeaders[k];
			Body bdHeaderToNail=bmHeader.envelopeBody();
			Point3d ptBmLeft = bdHeaderToNail.ptCen() - vx * .5 * bdHeaderToNail.lengthInDirection(vx);
			Point3d ptBmRight = bdHeaderToNail.ptCen() + vx * .5 * bdHeaderToNail.lengthInDirection(vx);
			Point3d ptTopV=pt1+vx*dMin;
			if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptTopV-csEl.ptOrg())&&vx.dotProduct(ptTopV-csEl.ptOrg())<vx.dotProduct(ptBmRight-csEl.ptOrg())){//ptTopV is on header
				double dBmW=el.dBeamWidth();//bmHeader.dD(vz);
				double dOffset;
				ptAllNailingOnTop.append(ptTopV);
				if(abs(dBmW-U(3.5))<dTolerance){//Is a 2x4 beam
					dOffset=dBmW/3; 
					//First depth realigning
					ptTopNailing.append(ptTopV+vz*dOffset);
					//Second depth realigning
					ptTopNailing.append(ptTopV+vz*dOffset*2);
				}
				else if(abs(dBmW-U(5.5))<dTolerance){//Is a 2x6 beam
					dOffset=dBmW/4; 
					//First depth realigning
					ptTopNailing.append(ptTopV+vz*dOffset);
					//Second depth realigning
					ptTopNailing.append(ptTopV+vz*dOffset*2);
					//Third depth realigning
					ptTopNailing.append(ptTopV+vz*dOffset*3);
				}
				
			}
		}
	}			
	ptAllNailingOnTop=lnTop.orderPoints(ptAllNailingOnTop);	
}

/////////////////////////////////////////////////////////////////////////////////////////
//Drawing 
Display dp(9);
//Top
for(int i=0;i<ptTopNailing.length();i++){
	
	String strOut; 
	String dx;dx.formatUnit(el.vecX().dotProduct(ptTopNailing[i]-el.ptOrg())*25.4,2,3);
	String dy;dy.formatUnit(el.vecY().dotProduct(ptTopNailing[i]-el.ptOrg())*25.4,2,3);
	String dz;dz.formatUnit(el.vecZ().dotProduct(ptTopNailing[i]-el.ptOrg())*25.4,2,3);
	strOut= "(" + dx + "," + dy + "," + dz + ")";
	dxaout("FrameNailTop",strOut);
	
	
	PLine plNailHead(vy);
	plNailHead.createCircle(ptTopNailing[i],vy,dRadius);
	PLine plNailBody(vz);
	plNailBody.addVertex(ptTopNailing[i]);
	plNailBody.addVertex(ptTopNailing[i]-vy*dLength);
	dp.draw(plNailHead);
	dp.draw(plNailBody);	
}

//Bottom
for(int i=0;i<ptBottomNailing.length();i++){
	
	String strOut; 
	String dx;dx.formatUnit(el.vecX().dotProduct(ptBottomNailing[i]-el.ptOrg())*25.4,2,3);
	String dy;dy.formatUnit(el.vecY().dotProduct(ptBottomNailing[i]-el.ptOrg())*25.4,2,3);
	String dz;dz.formatUnit(el.vecZ().dotProduct(ptBottomNailing[i]-el.ptOrg())*25.4,2,3);
	strOut= "(" + dx + "," + dy + "," + dz + ")";
	dxaout("FrameNailBottom",strOut);

	PLine plNailHead(vy);
	plNailHead.createCircle(ptBottomNailing[i],vy,dRadius);
	PLine plNailBody(vz);
	plNailBody.addVertex(ptBottomNailing[i]);
	plNailBody.addVertex(ptBottomNailing[i]+vy*dLength);
	dp.draw(plNailHead);
	dp.draw(plNailBody);	
}


for(int i=0;i<ptAllNailingOnTop.length();i++){
	ptAllNailingOnTop[i].vis(1);
}
																										bmTop.envelopeBody().vis(4);
																										















#End
#BeginThumbnail


































#End
