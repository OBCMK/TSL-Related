#Version 7
#BeginDescription
v:1.3: initial version (09/Feb/2007) 
Author: Santiago Ram
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
U(1,"mm");
	
PropDouble dGapRght(0,U(0),T("Beam Gap Right/Top"));
PropDouble dGapLft(1,U(0),T("Beam Gap Left/Bottom"));

String strBmSiteCut[]={T("Right/Top"),T("Left/Bottom"),T("Both")};
PropString prStrBmSiteCut(0,strBmSiteCut,T("Cut Options"),1);
int nSite=strBmSiteCut.find(prStrBmSiteCut);

	
PropString sDimStyle(2,_DimStyles,T("Dimstyle"));
PropInt nColor (0,171,T("Color"));


// bOnInsert   
if(_bOnInsert){
	showDialog();
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}

	
	TslInst tsl;
	String sScriptName= "Gaps for Beams"; // name of the script;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[1];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	//Parameters for clone tsl		
	lstPropInt.setLength(0);
	lstPropString.setLength(0) ;
	lstPropDouble.setLength(0) ;		

	lstPropString.append(prStrBmSiteCut);
	lstPropString.append(sDimStyle);
	lstPropDouble.append(dGapRght);
	lstPropDouble.append(dGapLft);
	lstPropInt.append (nColor);			


	for(int i=0;i<_Beam.length();i++)
	{
		Beam Bm=_Beam[i];	
		lstBeams.setLength(0);
		lstBeams.append(Bm);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);	
	}
	eraseInstance();
	return;
}


//one wall unless
if(_Beam.length()<1)
	return;
//

CoordSys cs[0];
Vector3d vx[0], vy[0], vz[0];
Point3d ptOrg[0];
Beam bmC[0];
double dC=0;
	
for (int i=0; i<_Beam.length(); i++)
{
	cs.append(_Beam[i].element().coordSys());
	vx.append(_Beam[i].element().coordSys().vecX());	
	vy.append(_Beam[i].element().coordSys().vecY());
	vz.append(_Beam[i].element().coordSys().vecZ());	
	ptOrg.append(_Beam[i].element().coordSys().ptOrg());		
}


if(_Beam.length()>0)
{
//	int bIsMyEnd(int bPositiveSide) const; // check if beam has an end tool on the side indicated
//int bIsCutStraight(int bPositiveSide) const; // check if beam is cut straight on the side indicated

	
	//verify if element is valid
	for (int i=0;i<_Beam.length();i++)
	{	
			
		
		Element el=_Beam[i].element();
		if(!el.bIsValid())
		{
			reportMessage("Element not valid");
			eraseInstance();
			return;
		}
		
		_Pt0=_Beam[i].ptCen();

		
		
		
		////////////////////////////////////////////////////////////
		
		
		

		//vecXD get me the direction left and right 
		// taking the element vecX  (wall)  or vecX/Y (roof)
		Vector3d vecXD;
		Vector3d vecYD;
		Vector3d vecZD;
		
		int nAngleBm=0;
		int nNoAngleBm=0;
		


		// for vertical and horizontal beams 
		if(_Beam[i].vecX().isParallelTo(el.vecX()) )
		{
			
			vecXD=el.vecX();
			vecYD=el.vecY();
			vecZD=el.vecZ();
			nNoAngleBm=1;
		}
		if(_Beam[i].vecX().isParallelTo(el.vecY()) )
		{
			vecXD=el.vecY();
			vecYD=el.vecX();
			vecZD=el.vecZ();
			nNoAngleBm=1;
		}
		
		if(nNoAngleBm==0)//angled beam
		{
			
			//X
			if(_Beam[i].vecX().dotProduct(el.vecY())>0)
				vecXD=_Beam[i].vecX();
			else
				vecXD=-_Beam[i].vecX();
			//Z	
			vecZD=el.vecZ();
			
			//Y
			vecYD=vecXD.crossProduct(vecZD);
			if(vecYD.dotProduct(el.vecY())<0)
				vecYD=-vecYD;
				nAngleBm=1;

		}
		vecXD.vis(_Pt0,1);
		vecYD.vis(_Pt0,2);
		vecZD.vis(_Pt0,3);
		
		
		
		_Pt0=_Beam[i].ptCen();
		

		//beam length
		double dBmLen=_Beam[i].dL();
		double dBmWid=_Beam[i].dW();
		
		if(nSite!=2)   //left or right
		{
			if( (dGapRght>=dBmLen) || (dGapLft>=dBmLen))  //gap should be smaller that beam
			{
				reportMessage("Beam gap greater that beam");
				eraseInstance();
				return;
			}
		}
		else
		{
			if( (dGapRght+dGapLft)>=dBmLen)  //both gaps should be smaller than beams 
			{
				reportMessage("Beam gap greater that beam");
				eraseInstance();
				return;
			}
		}
		
		// beam real body
		Body bdRLBd=_Beam[i].realBody();
		
		Point3d ptVert[]=bdRLBd.allVertices();
		//central line
		Line lnCent(bdRLBd.ptCen(),vecXD);
		//intersection points line-body
		Point3d ptIntBd[]=bdRLBd.intersectPoints(lnCent);
		Point3d ptRightTop;
		Point3d ptLeftDown;

		
		if(vecXD.dotProduct(ptIntBd[0]-bdRLBd.ptCen())>0)
		{
			ptRightTop=ptIntBd[0];
			ptLeftDown=ptIntBd[1];
		}
		else
		{
			ptRightTop=ptIntBd[1];
			ptLeftDown=ptIntBd[0];
		}
		
		ptRightTop.vis(3);
		ptLeftDown.vis(6);

//		vecYD.vis(ptRightTop,3);
		
		
					
		//Cut Points
		Point3d ptRghtCut;
		Point3d ptLeftCut;
		
		//point left / down
	//	Point3d ptLeftDown=_Beam[i].ptCen()-vecXD*dBmLen*.5;
		ptLeftDown.vis(3);
		
		//point right/ top
	//	Point3d ptRightTop=_Beam[i].ptCen()+vecXD*dBmLen*.5;
		ptRightTop.vis(3);
		
		//plane for element horizontal beams 
		
		Point3d ptPry[0];
		Point3d ptPryV[0];
	

	
		Point3d ptPryOrd[0];
		Point3d ptPryOrdV[0];

	
		Point3d ptTopProy[0];
		Point3d ptBottProy[0];
		int nTopChange=0;
		int nBottChange=0;
		//horizontal beam
		if(vecXD.dotProduct(el.vecX())>0&&nAngleBm==0)
		{
			Plane pnCent(bdRLBd.ptCen(),vecYD); //original        plano acostado
	//		pnCent.vis();
			PlaneProfile ppFrofBd=bdRLBd.shadowProfile(pnCent);
			PLine plSh[]=ppFrofBd.allRings();
			PLine plDef=plSh[0];			
			ptPry.append(plDef.vertexPoints(TRUE));
			ptPryOrd.append(lnCent.orderPoints(ptPry));
			
			Point3d ptTopH[0];
			Point3d ptBotH[0];
			
			for(int tb=0;tb<ptPryOrd.length();tb++)
			{
				if(vecXD.dotProduct(ptPryOrd[tb]-bdRLBd.ptCen())>0)
					ptTopH.append(ptPryOrd[tb]);
				else
					ptBotH.append(ptPryOrd[tb]);
			}
						
			//abajo izq
			int nBH=0;
			int nTH=0;
			
			if((ptBotH[0]-ptBotH[1]).isPerpendicularTo(vecXD))  //abajo es perpendicular con el plano H?
				nBH=1;
			
			//arriba derc
			if((ptTopH[0]-ptTopH[1]).isPerpendicularTo(vecXD))//arriba es perp con el plano V?
				nTH=1;
	
			
			Plane pnCentV(bdRLBd.ptCen(),vecZD);       //parado
			pnCentV.vis();
			PlaneProfile ppFrofBdV=bdRLBd.shadowProfile(pnCentV);
			PLine plShV[]=ppFrofBdV.allRings();
			PLine plDefV=plShV[0];			
			ptPryV.append(plDefV.vertexPoints(TRUE));
			ptPryOrdV.append(lnCent.orderPoints(ptPryV));
			
			Point3d ptTopV[0];
			Point3d ptBotV[0];

			for(int tb=0;tb<ptPryOrdV.length();tb++)
			{
				if(vecXD.dotProduct(ptPryOrdV[tb]-bdRLBd.ptCen())>0)
					ptTopV.append(ptPryOrdV[tb]);
				else
					ptBotV.append(ptPryOrdV[tb]);
			}
			
						
			//abajo izq
			int nBV=0;
			int nTV=0;
			
			//vertical es perp?
			if((ptBotV[0]-ptBotV[1]).isPerpendicularTo(vecXD))  //abajo es perp con el plano V?
				nBV=1;
				
			if((ptTopV[0]-ptTopV[1]).isPerpendicularTo(vecXD))  //abajo es perp con el plano V?
				nTV=1;

				
				///solo abajo			
			//ambos son perp entonces mando los puntos del arreglo original	
			if(nBH==1&&nBV==1)
			{
				ptBottProy=ptBotH;
			}
			
			//mando vertical pox no perpendicular
			if(nBH==1&&nBV==0)
			{
				ptBottProy=ptBotV;
				nBottChange=1;
			}
			//mando horizontal  x no perp
			if(nBH==0&&nBV==1)
			{
				ptBottProy=ptBotH;
			}
			
			//solo arriba
				//ambos son perp entonces mando los puntos del arreglo original	
			if(nTH==1&&nTV==1)
			{
				ptTopProy=ptTopH;
			}
			
			//mando vertical pox no perpendicular
			if(nTH==1&&nTV==0)
			{
				ptTopProy=ptTopV;
				nTopChange=1;
			}
			//mando horizontal  x no perp
			if(nTH==0&&nTV==1)
			{
				ptTopProy=ptTopH;
			}
		}
		
		//plane  element vertical Beams 
		else
		{
			Plane pnCent(bdRLBd.ptCen(),el.vecZ());
		//	pnCent.vis();
			PlaneProfile ppFrofBd=bdRLBd.shadowProfile(pnCent);
			PLine plSh[]=ppFrofBd.allRings();
			PLine plDef=plSh[0];			
			ptPry.append(plDef.vertexPoints(TRUE));
			ptPryOrd.append(lnCent.orderPoints(ptPry));
			
			for(int tb=0;tb<ptPryOrd.length();tb++)
			{
				if(vecXD.dotProduct(ptPryOrd[tb]-bdRLBd.ptCen())>0)
					ptTopProy.append(ptPryOrd[tb]);
				else
					ptBottProy.append(ptPryOrd[tb]);
			}

		}
		
		
		//top and bottom points in the beam for the analisis of angles of cut
	
		
//		for(int tb=0;tb<ptPryOrd.length();tb++)
//		{
//			if(vecXD.dotProduct(ptPryOrd[tb]-bdRLBd.ptCen())>0)
//				ptTopProy.append(ptPryOrd[tb]);
//			else
//				ptBottProy.append(ptPryOrd[tb]);
//		}

		
		// pt proyection 
		
		for(int k=0;k<ptTopProy.length();k++)
		{
			ptTopProy[k].vis(1);
		}
		
		for(int k=0;k<ptBottProy.length();k++)
		{
			
			ptBottProy[k].vis(2);
		}
		
		Vector3d vecCutAngleTR;
		Vector3d vecCutAngleBL;
		
		///////////////////////////////////////TOP
		int nTopRightRect=0;
		int nTopRightAngle=0;
			
	//	if(ptTopProy.length()==2)
		{
			Vector3d vecDirTop(ptTopProy[0]-ptTopProy[1]);
			vecDirTop.normalize();
			
			///////////////////////////////////horiziontal beams
			if(vecXD.isParallelTo(el.vecX()))
			{
				//rectangle beam
				if(vecDirTop.isPerpendicularTo(vecXD))
				{
					nTopRightRect=1;
				}
				else    //angled beam
				{
					if(vecDirTop.dotProduct(vecXD)<0)
					{
						vecDirTop=-vecDirTop;
					}
					
					//angled vector
					if(nTopChange==1)
						vecCutAngleTR=(vecDirTop.crossProduct(vecZD));
					else
					
						vecCutAngleTR=(vecDirTop.crossProduct(vecYD));
					if(vecCutAngleTR.dotProduct(vecXD)<0)
						vecCutAngleTR=-vecCutAngleTR;
					vecCutAngleTR.vis(ptRightTop,4);
					nTopRightAngle=1;
				}
			}
			
			else	////////////////////////////vertical beams
			{
				//vector will be in the same direction of el vecX
				if(vecDirTop.dotProduct(vecXD)<0)
				{
					vecDirTop=-vecDirTop;
				}
			
				//rectangular beam
				if(vecDirTop.isParallelTo(el.vecX())&&nAngleBm==0)
				{
					nTopRightRect=1;
				}
			
				else //angled beam
				{
					if(vecDirTop.dotProduct(vecXD)<0)
					{
						vecDirTop=-vecDirTop;
					}
					//angled vector
					vecCutAngleTR=(vecDirTop.crossProduct(vecZD));
					if(vecCutAngleTR.dotProduct(vecXD)<0)
						vecCutAngleTR=-vecCutAngleTR;
					vecCutAngleTR.vis(ptRightTop,4);
					nTopRightAngle=1;
				}
			}
		}
		
		////////////////////////////BOTTOM
		int nBottLeftRect=0;
		int nBottLeftAngle=0;
		
	//	if(ptBottProy.length()==2)
		{
			Vector3d vecDirBott(ptBottProy[0]-ptBottProy[1]);
			vecDirBott.normalize();
			
			/////////////////////////horizontal beams
			if(vecXD.isParallelTo(el.vecX()))
			{
				//rectangle beam
				if(vecDirBott.isPerpendicularTo(vecXD))
				{
					nBottLeftRect=1;
				}
				else    //angled beam
				{
					if(vecDirBott.dotProduct(vecXD)>0)
					{
						vecDirBott=-vecDirBott;
					}
					//angled vector  vecCutAngleBL
					if(nBottChange==1)
					{
						vecCutAngleBL=(vecDirBott.crossProduct(vecZD));
					}
					else
						vecCutAngleBL=(vecDirBott.crossProduct(vecYD));
					if(vecCutAngleBL.dotProduct(vecXD)>0)
						vecCutAngleBL=-vecCutAngleBL;
					vecCutAngleBL.vis(ptLeftDown,4);
					nBottLeftAngle=1;				
				}
			}
			else    //vertical beam
			{
				//vector will be in the same direction of el vecX
				if(vecDirBott.dotProduct(vecXD)<0)
				{
					vecDirBott=-vecDirBott;
				}
				vecDirBott.vis(ptBottProy[0],4);
				//rectangular beam
				if(vecDirBott.isParallelTo(el.vecX())&&nAngleBm==0)
				{
					nBottLeftRect=1;
				}	
				else //angled beam
				{
					//angled vector  vecCutAngleBL
					vecCutAngleBL=(vecDirBott.crossProduct(vecZD));
					if(vecCutAngleBL.dotProduct(vecXD)>0)
						vecCutAngleBL=-vecCutAngleBL;
					vecCutAngleBL.vis(ptLeftDown,4);
					nBottLeftAngle=1;	
				}
			}
		}
		
		//////////////RECTANGULAR CUTS

		// cut for top and right  beams			
		if(nTopRightRect==1)
		{	
			//Right cut point
			if(nSite==0||nSite==2)
			{
				ptRghtCut=ptRightTop-vecXD*dGapRght;
				
				ptRghtCut.vis();
				//R
				Cut ctRight(ptRghtCut,vecXD);
				_Beam[i].addToolStatic(ctRight,0);		
			}
		}
		
		// cut for bottom and left beams 
		if(nBottLeftRect==1)
		{
			//Left cut point
			if(nSite==1||nSite==2)
			{
				ptLeftCut=ptLeftDown+vecXD*dGapLft;
				
				ptLeftCut.vis();
				Cut ctLeft(ptLeftCut,-vecXD);
				_Beam[i].addToolStatic(ctLeft,0);
			}
		}
		
		
	
		////////////////////////////////////////////
		////////////////ANGLE CUTS
		
		// cut for top and right  beams			
		if(nTopRightAngle==1)
		{	
			//Right cut point
			if(nSite==0||nSite==2)
			{
				ptRghtCut=ptRightTop-vecXD*dGapRght;
				ptRghtCut.vis(3);
				//R
				Cut ctRight(ptRghtCut,vecCutAngleTR);
				_Beam[i].addToolStatic(ctRight,0);		
			}
		}
		// cut for bottom and left beams 
		if(nBottLeftAngle==1)
		{
			//Left cut point
			if(nSite==1||nSite==2)
			{
				ptLeftCut=ptLeftDown+vecXD*dGapLft;
				ptLeftCut.vis(5);
				Cut ctLeft(ptLeftCut,vecCutAngleBL);
				vecCutAngleBL.vis(ptLeftCut,3);
				_Beam[i].addToolStatic(ctLeft,0);
			}
		}
		
	}
}
eraseInstance();


#End
#BeginThumbnail


#End
