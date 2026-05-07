#Version 8
#BeginDescription
Version 1.31 Prevents arros on parallel walls
Version 1.3 Re-inserts the grading TSL
Veriosn 1.2 Will swap index for walls too close together
Version 1.1 Various Changes per Toll's request





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 31
#KeyWords 
#BeginContents
U(1,"inch");
double dTolerance=U(.01);

if(_bOnInsert){
	PrEntity ssE("\nSelect a set of elements",ElementWall());
  	if (ssE.go()) { 
		Entity ents[0];
    		ents = ssE.set(); 
    		for (int i=0; i<ents.length(); i++) {
			 ElementWall el = (ElementWall)ents[i]; 
			 _Element.append(el); 
		}
	}
}

if(_Element.length()==0){
	eraseInstance();
	return;
}

if(_bOnDbCreated  || _bOnElementConstructed || _bOnRecalc){
	for(int e=0; e < _Element.length(); e++){
		ElementWall el = (ElementWall) _Element[e];
		CoordSys csEl = el.coordSys();
		Vector3d vx = csEl.vecX();
		Vector3d vy = csEl.vecY();
		Vector3d vz = csEl.vecZ();
		Point3d ptOrg = _Pt0 = csEl.ptOrg();
		Line lnOrg(_Pt0,vx);
		Beam arBm[]=_Element[e].beam();
	
		if(arBm.length()==0){
			return;
		}
		Beam arBmV[]=vx.filterBeamsPerpendicularSort(arBm);
		PLine pl1=el.plOutlineWall();																							
		Point3d pts1[]=pl1.vertexPoints(1);
		double dFemaleWallWidth=abs(vz.dotProduct(pts1[0]-pts1[3]));
		Line lnBack(ptOrg-vz*dFemaleWallWidth, vx);
		Wall wl=(Wall)_Element0;
		double dWallLength=abs(vx.dotProduct(wl.ptStart()-wl.ptEnd()));
		double dOffFromEdges=U(5.5);
		Point3d ptMaxL = ptOrg+vx*dOffFromEdges;
		Point3d ptMaxR = ptOrg+vx*(dWallLength-dOffFromEdges);
	
		//Getting all elements in right T connection
		Element arEl[] = el.getConnectedElements();
		
		Point3d arPtInserts[0];
		double arDWallWidths[0];
		Entity arEntEls[0];
		String arNumbers[0];
		
		for(int i = 0; i < arEl.length(); i++){
			Element el2 = arEl[i];
			
			if(el2.vecX().isParallelTo(el.vecX()))continue;
			
			PLine pl2=el2.plOutlineWall();																							
			Point3d pts2[]=pl2.vertexPoints(1);
			Point3d ptMidInMale=PLine(pts2[0],pts2[1]).ptMid();
			Point3d ptExt[0];
			el2.plOutlineWall().vis();
			if(vz.dotProduct(ptMidInMale-ptOrg)>=0){
				ptExt=lnOrg.projectPoints(pts2);
			}
			else{
				ptExt=lnBack.projectPoints(pts2);
			}			
	
			Point3d ptL=ptExt[0]; // Left point of male element
			Point3d ptR=ptExt[ptExt.length()-1]; // Right point of male element	
			if(vx.dotProduct(ptL-ptR)>0){
				Point3d ptTmp=ptL;
				ptL=ptR;
				ptR=ptTmp;
			}			
			if(vx.dotProduct(ptL-ptMaxL)>0 && vx.dotProduct(ptR-ptMaxL)>0 && vx.dotProduct(ptMaxR-ptL)>0 && vx.dotProduct(ptMaxR-ptR)>0 ){ //Excluding end connections
			
			
				double dMaleWallWidth=abs(vx.dotProduct(pts2[0]-pts2[3]));
				PLine plTmp(ptL,ptR);
				Point3d ptIns=plTmp.ptMid();
				
				arDWallWidths.append(dMaleWallWidth);
				arPtInserts.append(ptIns);
				arEntEls.append((Entity) el);
				arNumbers.append(el2.number());
				//ptIns.vis(i+1);
			}
		}
		for(int i = 1; i < arPtInserts.length()-1; i++){
			double dd=Vector3d(arPtInserts[i]-arPtInserts[i-1]).length();
			if(dd<U(25)){
				arPtInserts.swap(i,arPtInserts.length()-1);
				arDWallWidths.swap(i,arPtInserts.length()-1);
				arEntEls.swap(i,arPtInserts.length()-1);
				arNumbers.swap(i,arPtInserts.length()-1);
			}
		}
		
		
		for(int i = 0; i < arPtInserts.length(); i++){	
		//	arPtInserts[i].vis(i+1);
	
		//	reportWarning("\nElement: " + arNumbers[i]);
			//Clone autoLadder tsl
			TslInst tsl;
			String sScriptName ="TIS_DET_AutoLadder"; // name of the script
			
			Vector3d vecUcsX = _XW;
			Vector3d vecUcsY = _YW;
			Beam lstBeams[0];
			Entity lstEnts[1];
			Point3d lstPoints[1];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			int bForceModelSpace = TRUE;
			 Map map;
			map.setInt("TOLL_COMPONENT",0);
				
			lstPropDouble.append(arDWallWidths[i]);
		
			lstEnts[0] = arEntEls[i];
			lstPoints[0] = arPtInserts[i];
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString,bForceModelSpace,map ); 
		}	
	}
}

//inser Grading TSL,   TIS_DET_GRADING
TslInst tsl;
String sScriptName ="TIS_DET_GRADING"; // name of the script
			
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Beam lstBeams[0];
Entity lstEnts[0];
lstEnts.append(_Element[0]);
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
int bForceModelSpace = TRUE;

tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString,bForceModelSpace ); 



eraseInstance();




#End
#BeginThumbnail






#End
