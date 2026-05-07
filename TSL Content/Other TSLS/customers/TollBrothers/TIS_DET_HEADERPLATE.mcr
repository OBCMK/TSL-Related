#Version 8
#BeginDescription
Verison 2.71:RL:Jan22,2010: Revised where "TIS_WAF_COMPONENT_DETAILS" TSL is inserted to be added once per Module
Verison 2.70 Bugfix top filler
Version 2.69 Bugfix (medcab issue)
Version 2.68 Packer above now gets correct module
Version 2.67 Check validity of opening for medical cabinets
Version 2.66 Removed Grading and naming for Jack studs
Version 2.65 Another attempt for the med cabs.
Version 2.64 Make TSL stop when it finds a med cab
Version 2.63 Will now find the module name on small openings
Verison 2.62 Looks for CAB or AP in Opening desrciption to delete cripples
Version 2.61 Removed 36 inch rule to double transom
Version 2.6 No top bracing created if no cripples are present
Version 2.5 Revised Top cripple bracing if wall has multiple openings
Version 2.4 Project Points to the exterior face of the wall. Check to see if header is down. Larger Body for opening
Version 2.3 Removed Check
Verison 2.2 BugFix Jack Over Ope
Version 2.1 Insert a component TSL on the walls
Version 2.0 Added bracing above top cripples
Version 1.9 Jan3 2008, Keep top criples if longer than 24 inch
Version 1.8 Revised when no header is found
Version 1.7 Filter out Plates and Sills when there is no Header found
v1.6 25-Oct-2007: RL Added filter for top side beams so they do not get deleted if opening is under 36 inchs.
v1.5: 10-Jul-2007: David Rueda (dr@hsb-cad.com)
v1.4: 05-Jul-2007: David Rueda (dr@hsb-cad.com)
v1.3: 28-Jun-2007: David Rueda (dr@hsb-cad.com)
v1.2: 27-Jun-2007: David Rueda (dr@hsb-cad.com)
v1.1: 27-Jun-2007: David Rueda (dr@hsb-cad.com)
v1.0: 14-Jun-2007: David Rueda (dr@hsb-cad.com)
*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 NORTH AMERICA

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
#FileState 0
#MajorVersion 2
#MinorVersion 71
#KeyWords 
#BeginContents
U(1,"inch");

double dTolerance=U(.01);
String sTslName="TIS_DET_HEADERPLATE"; // WARNING:  If change the tsl name, must set here the new name to cloning

PropString sMaterial1x4(0,"SPF",T("Material when new beam is 1x4"));
PropString sGrade1x4(1,"3",T("Grade when new beam is 1x4"));
PropString sMaterial1x6(2,"PONDPINE",T("Material when new beam is 1x6"));
PropString sGrade1x6(3,"0",T("Grade when new beam is 1x6"));
PropString sMaterial2x4(4,"SPF",T("Material when new beam is 2x4"));
PropString sGrade2x4(5,"2",T("Grade when new beam is 2x4"));
PropString sMaterial2x6(6,"HF",T("Material when new beam is 2x6"));
PropString sGrade2x6(7,"2",T("Grade when new beam is 2x6"));

// bOnInsert
if (_bOnInsert){
	
	showDialogOnce("_Default");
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
	String sScriptName = sTslName;

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	//lstPropInt.append();
	
	//lstPropDouble.append();
		
	lstPropString.append(sMaterial1x4);
	lstPropString.append(sGrade1x4);
	lstPropString.append(sMaterial1x6);
	lstPropString.append(sGrade1x6);
	lstPropString.append(sMaterial2x4);
	lstPropString.append(sGrade2x4);
	lstPropString.append(sMaterial2x6);
	lstPropString.append(sGrade2x6);
		
	for(int i=0; i<_Element.length();i++){
		lstEnts[0] = _Element[i];
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
	}
	eraseInstance();
	return;	
	
}//END if (_bOnInsert)

Element el=_Element0;
if(!el.bIsValid()){
	eraseInstance();
}

CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();
Point3d ptOrg=csEl.ptOrg();
_Pt0=ptOrg;
Beam arBmAll[]=el.beam();
Beam arBmHorizontal[]=vy.filterBeamsPerpendicularSort(arBmAll);
Beam arBmVertical[]=vx.filterBeamsPerpendicularSort(arBmAll);
Opening arOpAll[]=el.opening();

for(int o=0;o<arOpAll.length();o++){
	Opening op=arOpAll[o];
	int nAddTopBrace=1;
	CoordSys csOp=op.coordSys();
	Vector3d vxOp=csOp.vecX();
	Vector3d vyOp=csOp.vecY();
	Vector3d vzOp=csOp.vecZ();
	Point3d ptOrgOp=csOp.ptOrg();
	OpeningSF opSF=(OpeningSF)op;
	
	int bIsMedicalCab=FALSE;
	
	String str1;
	if(opSF.bIsValid())str1=opSF.descrSF();
	str1.makeUpper();

	String arStr2[]={"CAB","AP"};
	for(int s=0;s<arStr2.length();s++)
	{
		String str2=arStr2[s];
		
		if(str1.find(str2,0)>-1)
		{
			bIsMedicalCab=TRUE;
			break;	
		}
	}
	
	PLine plOp=op.plShape();
	Body bdOp(plOp,el.vecZ()*U(40),0);
	Point3d ptExtremeOpVY[]=bdOp.extremeVertices(vy);
	Point3d ptOpTop=ptExtremeOpVY[ptExtremeOpVY.length()-1];
	if(opSF.bIsValid())ptOpTop.transformBy(vy*opSF.dGapTop());// Added dTopGap
	Point3d ptExtremeOpVX[]=bdOp.extremeVertices(vx);
	Point3d ptOpLeft=ptExtremeOpVX[0];
	if(opSF.bIsValid())ptOpLeft.transformBy(-vx*opSF.dGapSide());
	
	//Getting beam hsbID d or e
	double dBdW=op.width()+U(2);
	if(opSF.bIsValid())dBdW+=opSF.dGapSide();
	Body bdOpShrinkedWidth(ptOrgOp+vxOp*op.width()*.5,vxOp,vyOp,vzOp,dBdW,op.height(),U(6),0,1,1);// Increased width
	Beam bmSupport;
	String sMaterialForVerticalBeams="DF";
	String sGradeForVerticalBeams="STUD";
	for(int b=0;b<arBmVertical.length();b++){				
		Beam bm=arBmVertical[b];
		Body bdBm=bm.realBody();
		if(bdOpShrinkedWidth.hasIntersection(bdBm)){
			if(bm.hsbId()=="79" || bm.hsbId()=="80" || bm.hsbId()=="89" || bm.hsbId()=="87" || bm.hsbId()=="74" || bm.hsbId()=="73"){
				bmSupport=bm;
				//bm.setMaterial(sMaterialForVerticalBeams);
				//bm.setGrade(sGradeForVerticalBeams);
			}
		}
	}	
	
	String sModule=bmSupport.module();
	int nColor=bmSupport.color();
	String sHsbId=1957;
	
	//Getting all headers over opening
	int bHeaderFound;
	Beam arBmHeader[0];
	Body bdOpShrinkedHeigth200(ptOrgOp,vxOp,vyOp,vzOp,op.width(),U(200),U(6),1,1,1);
	for(int b=0;b<arBmHorizontal.length();b++){				
		Beam bm=arBmHorizontal[b];
		Body bdBm=bm.realBody();
		if(bdOpShrinkedHeigth200.hasIntersection(bdBm) && bm.type() ==_kHeader ){
			arBmHeader.append(bm);
			bHeaderFound=true;
		}
	}			

	//Getting lower point of headers for this opening
	Point3d ptMostBottomHeader=csEl.ptOrg()+vy*U(20000);
	for(int h=0;h<arBmHeader.length();h++){
		Beam bmHeader=arBmHeader[h];
		Body bdHeader=bmHeader.envelopeBody();
		Point3d ptExtremeHeaderVY[]=bdHeader.extremeVertices(vy);
		Point3d ptBottomHeader=ptExtremeHeaderVY[0];
		if(ptMostBottomHeader.Z()>ptBottomHeader.Z()){
			ptMostBottomHeader=ptBottomHeader;	
		}
	}
	
	if(bIsMedicalCab)//It is a medical cabinet. Delete cripples
	{
		int arNTypesToDelete[]={ _kSFJackOverOpening, _kSFJackUnderOpening,_kBrace};
		for(int b=0;b<arBmAll.length();b++){
			if(arNTypesToDelete.find(arBmAll[b].type())>-1 &&  arBmAll[b].module()==sModule)arBmAll[b].dbErase();
			//End here for this opening
			//continue;
		}
	}
	else if(bHeaderFound){
		double dD=vy.dotProduct(ptMostBottomHeader-ptOpTop);
		Point3d ptStart=ptMostBottomHeader+vx*vx.dotProduct(ptOpLeft-ptMostBottomHeader)+vz*vz.dotProduct(ptOrg-ptMostBottomHeader);		
		double dNewBmLength=op.width()+opSF.dGapSide()*2;
		//Erasing beams in area
		if(U(.75)-dTolerance<=dD&&dD<=U(4.5)+dTolerance){ // Basical size to erase beams in area
			Body bdToFill(ptStart,vx,vy,vz,dNewBmLength,dD,el.dBeamWidth(),1,-1,-1);			
			for(int b=0;b<arBmAll.length();b++){ 						
				Beam bm=arBmAll[b]; 						
				Body bdBm=bm.envelopeBody(); 						
				if(bdBm.hasIntersection(bdToFill)){ 							
					if(bm.hsbId()!="79" && bm.hsbId()!="80"){
						bm.dbErase();	 						
					}
				} 					
			}				
		
			String sMessage="\nElement "+el.number()+" modified by "+sTslName+" tsl";
			
			//Creating beams
			double d1=U(.75);				
			double d2=U(1.5);
			double dBmWidth=el.dBeamWidth();
			if(U(.75)-dTolerance<=dD&&dD<U(1.5)-dTolerance){ //Only 1 (1xdBmWidth) beam
				Beam bm1;
				bm1.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d1,dBmWidth,1,-1,-1);
				bm1.setModule(sModule);
				bm1.setHsbId(sHsbId);
				bm1.setColor(nColor);
				bm1.assignToElementGroup(el, true, 0, 'Z');
				
				if((abs(dBmWidth-U(3.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x4);
					bm1.setGrade(sGrade1x4);
				}
				else if((abs(dBmWidth-U(5.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x6);
					bm1.setGrade(sGrade1x6);
				}
				
				reportMessage(sMessage);
			}
			
			if(U(1.5)-dTolerance<=dD&&dD<U(2.25)-dTolerance){ //Only 1 (2xdBmWidth) beam
				Beam bm2;
				bm2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2.setModule(sModule);
				bm2.setHsbId(sHsbId);
				bm2.setColor(nColor);
				bm2.assignToElementGroup(el, true, 0, 'Z');	
								
				if((abs(dBmWidth-U(3.5)))<dTolerance){
					bm2.setMaterial(sMaterial2x4);
					bm2.setGrade(sGrade2x4);			
				}
				else if((abs(dBmWidth-U(5.5)))<dTolerance){
					bm2.setMaterial(sMaterial2x6);
					bm2.setGrade(sGrade2x6);			
				}			
				
				reportMessage(sMessage);
			}
			
			if(U(2.25)-dTolerance<=dD&&dD<U(3)-dTolerance){ // 1 (1xdBmWidth) beam and 1 (2xdBmWidth) beam
				Beam bm1;
				bm1.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d1,dBmWidth,1,-1,-1);
				bm1.setModule(sModule);
				bm1.setHsbId(sHsbId);
				bm1.setColor(nColor);		
				bm1.assignToElementGroup(el, true, 0, 'Z');
				
				ptStart+=vy*-d1;
				Beam bm2;
				bm2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2.setModule(sModule);
				bm2.setHsbId(sHsbId);
				bm2.setColor(nColor);
				bm2.assignToElementGroup(el, true, 0, 'Z');	
				
				if((abs(dBmWidth-U(3.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x4);
					bm1.setGrade(sGrade1x4);
					bm2.setMaterial(sMaterial2x4);
					bm2.setGrade(sGrade2x4);			
				}
				else if((abs(dBmWidth-U(5.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x6);
					bm1.setGrade(sGrade1x6);
					bm2.setMaterial(sMaterial2x6);
					bm2.setGrade(sGrade2x6);			
				}			
			
				reportMessage(sMessage);
			}
		
			if(U(3)-dTolerance<=dD&&dD<U(3.75)-dTolerance){ // 2 (2xdBmWidth) beams
				Beam bm2;
				bm2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2.setModule(sModule);
				bm2.setHsbId(sHsbId);
				bm2.setColor(nColor);
				bm2.assignToElementGroup(el, true, 0, 'Z');					
				
				ptStart+=vy*-d2;
				Beam bm2No2;
				bm2No2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2No2.setModule(sModule);
				bm2No2.setHsbId(sHsbId);
				bm2No2.setColor(nColor);
				bm2No2.assignToElementGroup(el, true, 0, 'Z');	
				
				if((abs(dBmWidth-U(3.5)))<dTolerance){
					bm2.setMaterial(sMaterial2x4);
					bm2.setGrade(sGrade2x4);			
					bm2No2.setMaterial(sMaterial2x4);
					bm2No2.setGrade(sGrade2x4);						
				}
				else if((abs(dBmWidth-U(5.5)))<dTolerance){
					bm2.setMaterial(sMaterial2x6);
					bm2.setGrade(sGrade2x6);			
					bm2No2.setMaterial(sMaterial2x6);
					bm2No2.setGrade(sGrade2x6);						
				}			
			
				reportMessage(sMessage);
			}
		
			if(U(3.75)-dTolerance<=dD&&dD<U(4.5)-dTolerance){ // 2 (2xdBmWidth) beams and 1 (1xdBmWidth) beam and 
				Beam bm2;
				bm2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2.setModule(sModule);
				bm2.setHsbId(sHsbId);
				bm2.setColor(nColor);
				bm2.assignToElementGroup(el, true, 0, 'Z');					
	
				ptStart+=vy*-d2;
				Beam bm2No2;
				bm2No2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2No2.setModule(sModule);
				bm2No2.setHsbId(sHsbId);
				bm2No2.setColor(nColor);
				bm2No2.assignToElementGroup(el, true, 0, 'Z');	
	
				ptStart+=vy*-d2;
				Beam bm1;
				bm1.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d1,dBmWidth,1,-1,-1);
				bm1.setModule(sModule);
				bm1.setHsbId(sHsbId);
				bm1.setColor(nColor);
				bm1.assignToElementGroup(el, true, 0, 'Z');
	
				if((abs(dBmWidth-U(3.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x4);
					bm1.setGrade(sGrade1x4);
					bm2.setMaterial(sMaterial2x4);
					bm2.setGrade(sGrade2x4);			
					bm2No2.setMaterial(sMaterial2x4);
					bm2No2.setGrade(sGrade2x4);						
				}
				else if((abs(dBmWidth-U(5.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x6);
					bm1.setGrade(sGrade1x6);
					bm2.setMaterial(sMaterial2x6);
					bm2.setGrade(sGrade2x6);			
					bm2No2.setMaterial(sMaterial2x6);
					bm2No2.setGrade(sGrade2x6);						
				}			
				reportMessage(sMessage);
			}
		
			if(U(4.5)-dTolerance<=dD&&dD<=U(4.5)+dTolerance){ // 3 (2xdBmWidth) beams
				Beam bm2;
				bm2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2.setModule(sModule);
				bm2.setHsbId(sHsbId);
				bm2.setColor(nColor);
				bm2.assignToElementGroup(el, true, 0, 'Z');					
	
				ptStart+=vy*-d2;
				Beam bm2No2;
				bm2No2.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2No2.setModule(sModule);
				bm2No2.setHsbId(sHsbId);
				bm2No2.setColor(nColor);		
				bm2No2.assignToElementGroup(el, true, 0, 'Z');						
	
				ptStart+=vy*-d2;
				Beam bm2No3;
				bm2No3.dbCreate(ptStart,vx,vy,vz,dNewBmLength,d2,dBmWidth,1,-1,-1);
				bm2No3.setModule(sModule);
				bm2No3.setHsbId(sHsbId);
				bm2No3.setColor(nColor);
				bm2No3.assignToElementGroup(el, true, 0, 'Z');	
	
				if((abs(dBmWidth-U(3.5)))<dTolerance){
					bm2.setMaterial(sMaterial2x4);
					bm2.setGrade(sGrade2x4);						
					bm2No2.setMaterial(sMaterial2x4);
					bm2No2.setGrade(sGrade2x4);			
					bm2No3.setMaterial(sMaterial2x4);
					bm2No3.setGrade(sGrade2x4);			
				}
				else if((abs(dBmWidth-U(5.5)))<dTolerance){
					bm2.setMaterial(sMaterial2x6);
					bm2.setGrade(sGrade2x6);			
					bm2No2.setMaterial(sMaterial2x6);
					bm2No2.setGrade(sGrade2x6);			
					bm2No3.setMaterial(sMaterial2x6);
					bm2No3.setGrade(sGrade2x6);			
				}			
				reportMessage(sMessage); 
			}
		}
	}//END 	if(bHeaderFound)
	
	else{// If no header found	
		String sWallCode=el.code();
		sWallCode.makeUpper();
		if( sWallCode=="B" || sWallCode=="D" ){
			//Getting closer horizontal beam to opening
			double dBdH=op.height()+U(2);
			if(opSF.bIsValid())dBdH+=opSF.dGapTop();
			Body bdOpShrinked(ptOrgOp+vyOp*U(1),vxOp,vyOp,vzOp,op.width(),dBdH,U(6),1,1,1);// Moved 1" and Increased 2" up
			Beam bmOverOp;
			Point3d ptBmOverOpBottom;
			int arTypeIgnor[]={_kSFBottomPlate, _kSFTopPlate , _kSill };
			for(int b=0;b<arBmHorizontal.length();b++){				
				Beam bm=arBmHorizontal[b];
				Body bdBm=bm.realBody();
				if(bdOpShrinked.hasIntersection(bdBm) && arTypeIgnor.find(bm.type())==-1){
					bmOverOp=bm;
					break;
				}
			}
			int bNoRoomForNewBeam;
			//Getting all cripples
			Beam arBmCripples[0];
			Body bdBmOverOpRelocated=bmOverOp.envelopeBody();
			bdBmOverOpRelocated.transformBy(vy*U(.5));			
			for(int b=0;b<arBmAll.length();b++){
				Beam bm=arBmAll[b];
				Body bdBm=bm.envelopeBody();
				if(bdBmOverOpRelocated.hasIntersection(bdBm)&&bmOverOp!=bm){
					if(bm.type()== _kSFJackOverOpening ){//if(bm.hsbId()!="79" && bm.hsbId()!="80" && bm.hsbId()!="90" && bm.hsbId()!="88" ){
						if(bm.vecX().isParallelTo(vy)){ // Is Vertical -> Is cripple
							arBmCripples.append(bm);
						}
						if(bm.vecX().isParallelTo(vx)){ // Is horizontal -> Can't create a new beam here -> Process for op.width >36" won't be executed
							bNoRoomForNewBeam=true;
						}					
					}
				}
			}
			//Accomplishing condition depending on opening width (icludding side gaps)
			double opTotalWidth=op.width();
			if(opSF.bIsValid())opTotalWidth+=opSF.dGapSide()*2;
			if(opTotalWidth <= U(36)){ //Erase all cripples
			String arStrIdsKeep[]={"88","90"};
				for(int cr=0;cr<arBmCripples.length();cr++){
					if(arStrIdsKeep.find(arBmCripples[cr].hsbId())==-1 && arBmCripples[cr].solidLength()<U(24)){
						arBmCripples[cr].dbErase();
						nAddTopBrace=0;
					}
				}
			}
			
			//else if(!bNoRoomForNewBeam){ // Duplicate transom and stretch cripples to new transom
			//	//Creating copy of the found beam 
			//	Beam bmNew();
			//	bmNew=bmOverOp.dbCopy();
			//	//Relocating this new beam
			//	double dNewBmHeight=bmNew.dD(vy);
			//	bmNew.transformBy(vy*dNewBmHeight);
			//	for(int cr=0;cr<arBmCripples.length();cr++){
			//		arBmCripples[cr].stretchDynamicTo(bmNew);
			//	}
			//	
			//}
		}		
	}
	///Adding a top packer
	//Get hsbIds 214
	if(nAddTopBrace && !bIsMedicalCab){
		double dBdW2=op.width()+U(6);
		if(opSF.bIsValid())dBdW2+=opSF.dGapSide()*2;
		Body bdAllTop;
		Body bdOpTall(ptOrgOp-U(3)*vxOp,vxOp,vyOp,vzOp,dBdW2,U(200),U(6),1,1,1);bdOpTall.vis();
		int nAddTopFiller=0;
		Beam arBmTop[0];
		for(int v=0;v<arBmAll.length();v++){
			Beam bm=arBmAll[v];
			String arIds[]={"214","90","88"};
			if(bm.realBody().hasIntersection(bdOpTall) && bm.type()== _kSFJackOverOpening && bm.solidLength()>=U(0.75)){//Top Jack
				bdAllTop.combine(bm.realBody());
				arBmTop.append(bm);
				if(arIds.find(bm.hsbId())>-1)nAddTopFiller=1;
			}
		}
		
		if(nAddTopFiller){
			Point3d arPtBT[]=bdAllTop.extremeVertices(vyOp);
			if(arPtBT.length()==0)continue;
			Point3d arPtLR[]=Plane(arPtBT[1],vyOp).projectPoints(bdAllTop.extremeVertices(vx));
			
			Body bdCombine;
			int arTypeIgnor[]={_kSFBottomPlate, _kSFTopPlate , _kSill };
			for(int b=0;b<arBmHorizontal.length();b++){				
				Beam bm=arBmHorizontal[b];
				Body bmTop(ptOrgOp,vxOp,vyOp,vzOp,dBdW2,U(200),U(6),1,1,1);bdOpTall.vis();//Body bmTop(ptOpTop-U(2)*vy,vx,vy,vz,U(12),U(60),U(20),0,1,0);bmTop.vis(1);
				if(bmTop.hasIntersection(bm.realBody()) && arTypeIgnor.find(bm.type())==-1){
					bdCombine.combine(bm.realBody());
					nColor=bm.color();
				}
			}
			Point3d arPtLR1[]=Plane(arPtBT[1],vyOp).projectPoints(bdCombine.extremeVertices(vx));
			arPtLR1=Plane(el.ptOrg(),vz).projectPoints(arPtLR1);
			
			if(arPtLR1.length()>1){
	
				Beam bm1;
				bm1.dbCreate(arPtLR1[0],vx,vy,vz,vx.dotProduct(arPtLR1[1]-arPtLR1[0]),U(0.75),el.dBeamWidth(),1,-1,-1);
				bm1.setModule(sModule);
				bm1.setHsbId("93");
				bm1.setColor(nColor);
				bm1.setType(_kBrace);		
				bm1.assignToElementGroup(el, true, 0, 'Z');
				
				if((abs(el.dBeamWidth()-U(3.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x4);
					bm1.setGrade(sGrade1x4);
				}
				else if((abs(el.dBeamWidth()-U(5.5)))<dTolerance){
					bm1.setMaterial(sMaterial1x6);
					bm1.setGrade(sGrade1x6);
				}
				for(int t=0;t<arBmTop.length();t++){	
					if(arBmTop[t].realBody().hasIntersection(bm1.realBody())) arBmTop[t].stretchDynamicTo(bm1);
				}
			}
		}
	}
}//END for(int o=0;o<arOpAll.length();o++){
	
String arStringDoneComponents[0];

arBmAll=el.beam();

//loop over each beam and see if it needs a module name change
for(int i=arBmAll.length()-1;i>-1;i--){
	Beam bm= arBmAll[i];
	Beam arBmPerComponent[0];
	String strCurrentMod;
	
	//meet these conditions
	if(!bm.panhand().bIsValid() && bm.module().length()>1 && arStringDoneComponents.find(bm.module())==-1){
		//append it to the list
		arBmPerComponent.append(bm);
		arStringDoneComponents.append(bm.module());
		strCurrentMod=bm.module();
		
		//now find beams with the same module name. Remove form original list.
		for(int j=i-1;j>-1;j--){
			if(arBmAll[j].module()==strCurrentMod){
				arBmPerComponent.append(arBmAll[j]);
				arBmAll.removeAt(j);
				i--;
			}
		}
		//remove first one found as well
		arBmAll.removeAt(i);
	}
	else continue;
	
	if(arBmPerComponent.length()>0){
		arStringDoneComponents.append(strCurrentMod);
	
	
		String strScriptName = "TIS_WAF_COMPONENT_DETAILS"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		lstBeams.append(arBmPerComponent);
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];		

		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,lstPropInt, lstPropDouble, lstPropString ); // create new instance	
	}
	
}
	
	
eraseInstance();
return;


































#End
#BeginThumbnail



































#End
