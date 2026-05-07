#Version 7
#BeginDescription
Version 1.5  16.05.2006   rh@hsb-cad.com
   - bugFix Versatzrichtung CNC Bearbeitungen
Version 1.4   28.04.2006   rh@hsb-cad.com
   - Giebelwand Funktionalität ergänzt
Version 1.3   12.04.2006   th@hsbCAd.de
   - bugFix
   - Ausblattung Pfette entfernt
Version 1.2   12.04.2006   th@hsbCAd.de
   - bugFix Fräslinie, Referenzpunkt geändert
   - benötigt  hsbFräslinie, Version 1.1 und hsbSägelinie Version 1.1
Version 1.1   05.04.2006   rh@hsb-cad.com
   - erzeugt einen Pfettenausschnitt in einer Wand
   - erfordert die TSL's 'hsbSägelinie' und 'hsbFräslinie' in der Zeichung
   







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*
1.3 th@hsbCAD.de language independency, beamcut for beam removed
1.2 th@hsbCAd.de	bugFix millingline, ref pointfor milling changed
Author: Roberto Hallo, rh@hsb-cad.com
Version: 1.0
Date: 2006/Mar/31

Modified by: Roberto Hallo, rh@hsb-cad.com
Date: 2006/Apr/5
Version: 1.0.1

Modified by: Roberto Hallo, rh@hsb-cad.com
Date: 2006/Apr/26
Version: 2.0

*/

// basics and props
	U(1,"mm");

	PropDouble dLateralOffset(0, U(5), (T("Lateral Offset")));
	PropString sToolZones(0, "", T("Sawing Zones") + " " + T("(Seperate by ';')"));
	PropInt nMillZone (0,2,T("Milling Zone"));
	PropDouble dMillDepth(1, U(95), (T("Depth Milling")));
/*	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
*/
	int nCounter =-1;
// bOnInsert
	if(_bOnInsert){
	
		_Beam.append(getBeam("\n" + T("Select beam")));
		_Element.append(getElement("Select Element"));
		showDialog();
			
		nCounter = 0;
		
	}//End On Insert

//Collect element
	Element el = _Element [0];
	Beam bm = _Beam[0];
	Sheet arSh[] = el.sheet();
	Beam bmZ [] = el.beam();
	int i = arSh.length()-1;

//Coordinate System of Element
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

//Get Beam size
	double dBh = bm.dD(vy);
	double dBw = bm.dD(vx);
		
	Plane plP (el.ptOrg()-vz*(el.zone(0).dH()),vz);
	Line ln (bm.ptCen(), bm.vecX());
	_Pt0 = ln.intersect(plP,0);
	_Pt0.vis();
	double dth1;

	for (int i = 0; i <= 3; i++)
	{
		dth1 += el.zone(i).dH();
	}
	
//Points for the Beamcut

	Vector3d vecBmX = bm.vecD(vx);
		vecBmX.vis(_Pt0);
	//Point3d ptSide = bm.ptCen()-bm.vecY()*dBw*.5;
	//Point3d ptSide = bm.ptCen()-vx*dBw*.5;
	Point3d ptSide = bm.ptCen()-vecBmX *dBw*.5;

	ptSide.vis();
	Line lnSh(ptSide,bm.vecX());
	Point3d ptSh = _Pt0 + vz*dth1;
	Plane plSheet (ptSh,vz);
	Point3d ptCut1= lnSh.intersect(plSheet,0);
	ptCut1.vis();
	//Point3d ptSide2 = bm.ptCen()+bm.vecY()*dBw*.5;
	//Point3d ptSide2 = bm.ptCen()+vx*dBw*.5;
	Point3d ptSide2 = bm.ptCen()+vecBmX *dBw*.5;
	ptSide2.vis();
	Line lnSh2(ptSide2,bm.vecX());
	Point3d ptCut2 = lnSh2.intersect(plP,0);
	ptCut2.vis();
	//ptCut2= ptCut2+vz*dth1;
	//ptCut2.vis();
	Point3d ptSh2 = _Pt0 + vz*(dth1-el.zone(3).dH());
	ptSh2.vis();
	Plane plSheet2(ptSh2,vz);
	Point3d ptSh3 = lnSh2.intersect(plSheet2,0);
	ptSh3.vis();
	LineSeg lnSeg (ptCut2,ptCut1);
	Point3d ptSideL = lnSh2.intersect(plSheet ,0);
	ptSideL.vis();
	Point3d ptMi = lnSeg.ptMid();
	ptMi.vis();
	
	Point3d ptCut11 = ptCut1-vz*el.zone(3).dH();
	//ptCut11.vis();
	LineSeg lnSeg1 (ptSh3,ptCut11);
	Point3d ptMid2 = lnSeg1.ptMid();
	ptMid2.vis();
	
	Body bdBeam = bm.realBody();
	Point3d ptBmExt []= bdBeam.extremeVertices(vz);
	ptBmExt[0].vis(2);
	Point3d ptBmExt2 []= bdBeam.extremeVertices(vx);
	ptBmExt2 [0].vis(2);
	
		
	Plane plPt0 (_Pt0,vz);
	Line lns (ptSide,bm.vecX());
	Point3d pts = lns.intersect(plPt0 ,0);
	pts.vis();

	Line lnss (ptSide2,bm.vecX());
	Point3d ptss = lnss.intersect(plPt0 ,0);
	ptss.vis();
	
	Point3d pts1 = lns.intersect(plSheet,0);
	pts1.vis(2);
	Point3d ptss1 = lnss.intersect(plSheet,0);
	ptss1.vis(2);
	
	PLine plCut;
	plCut.addVertex(ptss);
	plCut.addVertex(ptss1);
	plCut.addVertex(pts1);
	plCut.addVertex(pts);
	Body bdCut(plCut,vy,1);
	bdCut.vis();

	Point3d ptCuts1 [] = bdCut.extremeVertices(vx);
	ptCuts1 [0].vis(1);
	Point3d ptCuts2 [] = bdCut.extremeVertices(-vx);
	ptCuts2 [0].vis(1);

	Plane plZone1(el.zone(3).ptOrg(),vz);
	Point3d pts12 = lns.intersect(plZone1,0);
	pts12.vis();
		
	Point3d ptss12 = lnss.intersect(plZone1,0);
	ptss12.vis();
	
	PLine plSS;
	plSS.addVertex(pts12);
	plSS.addVertex(pts1);
	plSS.addVertex(ptss1);
	plSS.addVertex(ptss12);
	Body bdSS (plSS,vy,1);
	
	Point3d ptSS1 []=bdSS.extremeVertices(vx);
	Point3d ptSS2 []=bdSS.extremeVertices(-vx);
	
	double ddistan = vz.dotProduct(ptBmExt[0]-_Pt0);
	
	//Check cases
	if( ddistan>0.0001 )
	{
	//double dVecx = abs(vx.dotProduct(ptCut1-ptCut2));
	double dVecx = abs(vx.dotProduct(ptCuts1 [0]-ptCuts2 [0]));
	BeamCut bmCS1 (ptMi-vz*(el.zone(3).dH()-6), vz,vx,vy, (dth1-el.zone(3).dH()+2),dVecx+dLateralOffset*2 ,dBh+dLateralOffset*2 ,0,0,0);
	bmCS1.cuttingBody().vis(5);
	bmCS1.addMeToGenBeamsIntersect(arSh);
	//bmCS1.addMeToGenBeamsIntersect(bmZ);
	
	double dVecx2 =abs(vx.dotProduct(ptSS1 [0]-ptSS2 [0]));
	BeamCut bmCS2 (ptMid2,  vz,vx,vy,(el.zone(3).dH()+1),dVecx2+dLateralOffset*2 ,dBh+dLateralOffset*2 ,1,0,0);
	bmCS2.cuttingBody().vis(5);
	bmCS2.addMeToGenBeamsIntersect(arSh);
	bmCS2.addMeToGenBeamsIntersect(bmZ);
	
	Point3d ptCut3 = lnSh2.intersect(plP,0);
	Point3d ptCut4 = ptCut1-vz*dth1;
	Point3d ptCut5 = lnSh.intersect(plP,0);
	
	//Display pline	
	PLine plBeam;
	plBeam.addVertex (ptCut3-vy*dBh*.5);
	plBeam.addVertex (ptCut3+vy*dBh*.5);	
	plBeam.addVertex (ptCut4+vy*dBh*.5);
	plBeam.addVertex (ptCut4-vy*dBh*.5);
	plBeam.close();

	Display disp(2);
	disp.draw(plBeam);
	
	PLine plBeam1;
	plBeam1.addVertex (ptCut3-vy*dBh*.5);
	plBeam1.addVertex (ptCut3+vy*dBh*.5);
	plBeam1.addVertex (ptCut5+vy*dBh*.5);
	plBeam1.addVertex (ptCut5-vy*dBh*.5);
	plBeam1.addVertex (ptCut3-vy*dBh*.5);
	plBeam1.addVertex (ptCut5+vy*dBh*.5);
	plBeam1.addVertex (ptCut3+vy*dBh*.5);
	plBeam1.addVertex (ptCut5-vy*dBh*.5);
	
		
	Display disp1(7);
	disp1.draw(plBeam1);
	_Map.setPLine("plNN", plBeam);
	}
	else
	{	
	BeamCut bmCut(_Pt0,bm.vecX(),bm.vecY(),bm.vecZ(),600,dBw+(dLateralOffset*2),dBh*2+dLateralOffset,0,0,.5);
	//BeamCut bmCut(_Pt0,vx,vy,vz,600,dBw+(dLateralOffset*2),dBh*2+dLateralOffset,0,0,.5);
	bmCut.cuttingBody();
	bmCut.addMeToGenBeamsIntersect(arSh);
	//bmCut.addMeToGenBeamsIntersect(bmZ);

	PLine plBeam1;
	plBeam1.addVertex (ptBmExt[0]);
	plBeam1.addVertex (ptBmExt[0]-vx*dBw);
	plBeam1.addVertex (ptBmExt[0]-vx*dBw-vy*dBh);
	plBeam1.addVertex (ptBmExt[0]-vy*dBh);
	plBeam1.addVertex (ptBmExt[0]);
	plBeam1.addVertex (ptBmExt[0]-vx*dBw-vy*dBh);
	plBeam1.addVertex (ptBmExt[0]-vx*dBw);
	plBeam1.addVertex (ptBmExt[0]-vy*dBh);
	Display disp1(7);
	disp1.draw(plBeam1);
	
	}

	int nZoneLine[0];
	for (int i = -5; i <=5 ; i++)
	{
		String sToken = sToolZones.token(i, ";");
		int nZn = sToken.atoi();
		if (nZn != 0)
			nZoneLine.append(nZn);
	}

//Saw Plines	
	Point3d ptArTop [0];
	if( ddistan>0.0001 )
	{
		//Pline one
		PLine plOp1;
		plOp1.addVertex (ptSS1[0]-vx*dLateralOffset+vy*dBh*.5);
		plOp1.addVertex (ptSS1[0]-vx*dLateralOffset-vy*((dBh*.5)+dLateralOffset));
		plOp1.addVertex (ptSS2[0]+vx*dLateralOffset-vy*((dBh*.5)+dLateralOffset));
		plOp1.addVertex (ptSS2[0]+vx*dLateralOffset+vy*dBh*.5);
			
	
		//Pline two
		Point3d ptSaw = ptSS2[0]-vz*(el.zone(3).dH());
		Point3d ptCut11 = ptCut1-vz*el.zone(3).dH();
		
		PLine plOp2;
		plOp2.addVertex (ptCuts1 [0]-vx*dLateralOffset+vy*dBh*.5);
		plOp2.addVertex (ptCuts1 [0]-vx*dLateralOffset-vy*((dBh*.5)+dLateralOffset));
		plOp2.addVertex (ptCuts2 [0]+vx*dLateralOffset-vy*((dBh*.5)+dLateralOffset));
		plOp2.addVertex (ptCuts2 [0]+vx*dLateralOffset+vy*dBh*.5);
		
		
		if(nCounter==0)
		{
			//Prepare to clone the Saw lines TSL	
			TslInst tslSaw;
			String sScriptName = "hsbSägelinie"; // name of the script for sawLines
			Vector3d vecUcsX = _XW;
			Vector3d vecUcsY = _YW;
	
			Beam lstBeams[0];		
			Entity lstEnts[1];
			lstEnts.setLength(0);
			lstEnts.append(el);
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
	
			//Parameters for clone tsl		
			lstPropString.setLength(0);
			lstPropString.append("Left");
			lstPropString.append("Against course");
			lstPropString.append("No");

			lstPoints.setLength(0) ;
			lstPoints.append (el.ptOrg());
				
	//Plines points for sawline
		Point3d pt []= plOp2.vertexPoints(FALSE);
		for (int i=0; i<pt.length(); i++)
			lstPoints.append(pt[i]);
			
			for (int i=0; i<nZoneLine.length()-1; i++)
				{
					lstPropDouble.setLength(0);
				lstPropDouble.append (el.zone(nZoneLine[i]-1).dH());//el.zone(3).dH()
				lstPropDouble.append (0);
				lstPropInt.setLength(0);
				lstPropInt.append (nZoneLine[i]-1);//Zone for cloned tsl
				lstPropInt.append (1);//Tooling index for cloned tsl	
				tslSaw.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
				}
			
			
			lstPoints.setLength(0) ;
			lstPoints.append (el.ptOrg());
				
			Point3d ptA []= plOp1.vertexPoints(FALSE);
			for (int i=0; i<pt.length(); i++)
				lstPoints.append(ptA[i]);
			
			lstPropDouble.setLength(0);
			lstPropDouble.append (el.zone(3).dH());//el.zone(3).dH()
			lstPropDouble.append (0);
			lstPropInt.setLength(0);
			lstPropInt.append (3);//Zone for cloned tsl
			lstPropInt.append (1);//Tooling index for cloned tsl	
			tslSaw.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 

		}
	}
	else	
	{
		Point3d ptBody = ptMid2 + vx *(( dBw*.5)+dLateralOffset);
	Body bdSheet (ptBody, vx,vy,vz,dBw+U(50),U(1000),U(700),0,.5,0);
	bdSheet.vis();
	
	Sheet arSheet [0];
	Point3d masAlto[0];
	int nPosition [0];
	
	for(int j = 0; j<nZoneLine.length(); j++)
		{
		arSheet.setLength(0);
		Sheet arSheetTemp [] = el.sheet(nZoneLine[j]);
		for (int i=0; i<arSheetTemp.length();i++)
			{
			Body bdSheetAux = arSheetTemp[i].envelopeBody();
			if(bdSheet.hasIntersection( bdSheetAux)   )
					arSheet.append(arSheetTemp[i]);
			}
		Point3d ptAux1;
		Point3d ptAuxi[0];
		Line lnProy (ptBody, vy);
		double dDist=0,dHeight = 0;
		for(int p=0; p<arSheet.length();p++)
			{
			Body bdSheetpt = arSheet[p].realBody();
			Point3d ptAux[] = bdSheetpt.extremeVertices(-vy);
			ptAuxi=lnProy.projectPoints(ptAux);
			for(int i=0; i<ptAuxi.length();i++)
				{
				dDist = vy.dotProduct(ptAuxi[i]-el.ptOrg());
				if(dDist>dHeight)
					{
					ptAux1=ptAuxi[i];
					dHeight=dDist;
					}//end if
				}//next i
				//ptArTop.append(ptAux[0]);
			}
		ptArTop.append(ptAux1);					
		nPosition.append(nZoneLine[j]);
		}
		
		if(nCounter ==0)
		{
		//Prepare to clone the Saw lines TSL	
	TslInst tslSaw;
	String sScriptName = "hsbSägelinie"; // name of the script for sawLines
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	
	Beam lstBeams[0];		
	Entity lstEnts[1];
	lstEnts.setLength(0);
	lstEnts.append(el);
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	//Parameters for clone tsl		
	lstPropString.setLength(0);
	lstPropString.append(T("Right"));
	lstPropString.append(T("Against course"));
	lstPropString.append(T("No"));


	for(int i =0;i<nZoneLine.length();i++)
			{
			lstPoints.setLength(0);
			lstPoints.append (_Pt0);// TH 12.04.2006 el.ptOrg()
			int k= nZoneLine[i];
			int j= nPosition.find(k);
			
			lstPoints.append(ptArTop[j]);
			lstPoints.append(ptBody-vy*((dBh*.5)+dLateralOffset));
			lstPoints.append(ptBody-vy*((dBh*.5)+dLateralOffset)-vx*(dBw+(dLateralOffset*2)));
			lstPoints.append(ptArTop[j]-vx*((dLateralOffset*2)+dBw));
						
			lstPropDouble.setLength(0);
			lstPropDouble.append (el.zone(nZoneLine[i]).dH());//el.zone(3).dH()
			lstPropDouble.append (0);
			lstPropInt.setLength(0);
			lstPropInt.append (nZoneLine[i]);//Zone for cloned tsl
			lstPropInt.append (1);//Tooling index for cloned tsl	
			tslSaw.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 

			}
		}
		
	}

if (nCounter ==0)
{
	Point3d ptCut3 = lnSh2.intersect(plP,0);
	Point3d ptCut4 = ptCut1-vz*dth1;
	Point3d ptCut5 = lnSh.intersect(plP,0);

////Prepare to clone the Millinglines TSL
	TslInst tslMill;
	String sScrName = "hsbFräslinie"; // name of the script for millingLines
	Vector3d vecUX = _XW;
	Vector3d vecUY = _YW;
	
	Beam lstBeamsMill[0];		
	Entity lstEntsMill[1];
	lstEntsMill.setLength(0);
	lstEntsMill.append(el);
	Point3d lstPointsMill[0];
	int lstPropIntMill[0];
	double lstPropDoubleMill[0];
	String lstPropStringMill [0];
		
//Parameters for clone tsl		
	lstPropIntMill.setLength(0);
	lstPropStringMill.setLength(0);
	lstPropDoubleMill.setLength(0);
		
	lstPropIntMill.append (nMillZone);//Zone for cloned tsl
	lstPropIntMill.append (1);//Tooling index for cloned tsl	
	lstPropStringMill.append(T("Left"));
	lstPropStringMill.append(T("Against course"));
	lstPropStringMill.append(T("No"));
	lstPropDoubleMill.append (dMillDepth);//el.zone(3).dH()
	lstPointsMill.setLength(0) ;
	lstPointsMill.append (_Pt0);// TH 12.04.2006 el.ptOrg()
	

if(ddistan>0.0001)	
{
		
	Beam arBeamHor[] = vy.filterBeamsPerpendicularSort(el.beam());
	Beam bmTopPlate,bmAux;
	double dHeight = 0;
	double dDist;

	for(int i=0; i<arBeamHor.length();i++)
		{
			bmAux= arBeamHor[i];
			Body bdTop = bmAux.envelopeBody ();
			Point3d arptVertex[] =bdTop.extremeVertices(-vy);
			dDist= vy.dotProduct(arptVertex[0]-el.ptOrg());
				if(dDist>dHeight)
				{
					dHeight=dDist;
					bmTopPlate=arBeamHor[i];
				}//end if
		}//next i

					Body bd2 = bmTopPlate.envelopeBody();
					Body bd3 = bm.envelopeBody();
	
					if( bd2.hasIntersection(bd3))
					{
						Point3d ptExt [] = bd2.extremeVertices(vy);
						double dmov= vx.dotProduct(ptCuts2 [0]-ptExt[0]);
						Point3d ptFi = ptExt[0]+vx*(dmov);
						Point3d ptFi2 = ptFi - vx*(vx.dotProduct(ptCuts2 [0]-ptCuts1 [0]));
						
						double dDistF1 = vy.dotProduct(ptFi -(ptCuts2 [0]-vy*dBh*.5));
												
						PLine plOp2;//pline for the millingline
						plOp2.addVertex(ptFi+vx*dLateralOffset);
						plOp2.addVertex(ptFi-vy*dDistF1+vx*dLateralOffset);
						plOp2.addVertex(ptFi2 -vy*dDistF1-vx*dLateralOffset);
						plOp2.addVertex(ptFi2-vx*dLateralOffset);
															
						
						Point3d ptM []= plOp2.vertexPoints(FALSE);
							for (int i=0; i<ptM.length(); i++)
								lstPointsMill.append(ptM[i]);
					}//end if has
		//		  }//end if R
		//  	    }//next for 
					
		tslMill.dbCreate(sScrName, vecUX,vecUY,lstBeamsMill, lstEntsMill,lstPointsMill,lstPropIntMill, lstPropDoubleMill,lstPropStringMill ); 
}
else
{
	Beam bmTopPlate,bmAux,bmBottom;
	double dHeight = 0;
	double dDist,dDist2;
						
		for(int i=0; i<bmZ.length();i++)
			{
			bmAux= bmZ[i];
			Body bdTop = bmAux.envelopeBody ();
			Point3d arptVertex[] =bdTop.extremeVertices(-vy);
			dDist= vy.dotProduct(arptVertex[0]-el.ptOrg());
				if(dDist>dHeight)
				{
					dHeight=dDist;
					bmTopPlate=bmZ[i];
				}//end if
			}//next i

			Body bd2 = bmTopPlate.envelopeBody();
			Body bd3 = bm.envelopeBody();
			double dbmTopPlateH = bmTopPlate.dD(vy);
			if(bd2.hasIntersection(bd3))
				{
						
						Point3d ptExt [] = bd2.extremeVertices(-vy);
						
						Point3d ptAu= bm.ptCen()-vx*(dBw*.5+dLateralOffset-1);
						double dmov= vx.dotProduct(ptAu-ptExt[0]);
						Point3d ptFi = ptExt[0]+vx*(dmov);
						ptFi.vis();
						Point3d ptFi2 = ptFi + vx*(dBw+dLateralOffset);
						
						double dDistF1 = vy.dotProduct(ptFi-(ptCut3-vy*dBh*.5-vx*dLateralOffset));
						double dDistF2 = vy.dotProduct(ptFi2-(ptCut4-vy*dBh*.5+vx*dLateralOffset));
						Point3d ptF1= ptCut3-vy*dBh*.5-vx*dLateralOffset +vy*dDistF1;
						Point3d ptF2 = ptCut4-vy*dBh*.5+vx*dLateralOffset + vy*dDistF2;
						
						Point3d ptPlan = bmTopPlate.ptCen()-bmTopPlate.vecZ()*dbmTopPlateH;
						ptPlan.vis();
						//Plane plAuxTP (ptPlan,bmTopPlate.vecZ());
						Line lnAux (ptPlan,bmTopPlate.vecX());
						Plane plAuxTP (ptCut3,vx);
						Point3d ptFF1 = lnAux.intersect(plAuxTP,0);
									
									
						PLine plOp2;//pline for the millingline
						plOp2.addVertex(ptFF1+vx*dLateralOffset);// 12.04.2006 TH (ptF1 - vx * 1)
						plOp2.addVertex(ptCut3-vy*dBh*.5+vx*dLateralOffset);
						plOp2.addVertex(ptCut4-vy*dBh*.5-vx*dLateralOffset);
						plOp2.addVertex(ptFF1-vx*(dBw+dLateralOffset));
						
						Point3d ptM []= plOp2.vertexPoints(FALSE);
							
							for (int i=0; i<ptM.length(); i++)
								lstPointsMill.append(ptM[i]);
				
					}//end if has
								
		tslMill.dbCreate(sScrName, vecUX,vecUY,lstBeamsMill, lstEntsMill,lstPointsMill,lstPropIntMill, lstPropDoubleMill,lstPropStringMill ); 
	
}
	
}
	
//UCS for debug mode
	vx.vis(ptOrg);
	vy.vis(ptOrg);
	vz.vis(ptOrg);	
	
	_Pt0.vis();
	_X0.vis(_Pt0);
	_Y0.vis(_Pt0);
	_Z0.vis(_Pt0);

assignToElementGroup ( el, TRUE, 0, 'E' );





#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`2I
M"3RQQ[5#EV*42<`*,`8J+W+"@84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0(*!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`=*!``3["C1&4JJ6Q3K8
M`H`*`"@`H`*`'I$S>P]:ER2*4;DZ(J#C\ZANY:5AU(84`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0(*!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M')^[^='J9RJ*(X*._)I7.:51R%I$%"N@Z@H`*`"@!RHS=!^-)M(:5R=(E7GJ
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
MT")*V-@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@".L#$*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`!UIK<:W)*V-
M0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@".L#
M$*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`!UIK<:W)*V-0H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@".L#$*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`!UIK<:W)*V-0H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@".L#$*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`!UIK<:W)*V-0H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@".L#$*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`4=:I;C6X^M34*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`CK`Q"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`%'6J6XUN/K4U"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`(ZP,0H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@!1UJEN-;CZU-0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@".L#$*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`4=:J.XX[CZU-0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@".L#$*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`4=:J.XUN/K4U"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`(ZP,0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!1U
MJH[C6X^M34*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`CK`Q"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``=:I;C6Y
M)6IJ%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
#`/_9
`








#End
