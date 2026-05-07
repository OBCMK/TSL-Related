#Version 7
#BeginDescription
v:1.1: iversion (19/Oct/2006) 
v:1.0: initial version (10/Oct/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com)

- This Tsl makes a dimensioning for the opening in the zone 0 and in relation with the sheets in the differents zones.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents

Unit(1,"mm"); // script uses mm

PropString strDimStyle(0,_DimStyles,"Dim style");
PropInt nColorIndex(0,3,"Header color");

String arAllZones[]={"Use zone index","All"};
PropString strAllZones(2,arAllZones,"Zones to use");

int arZone[]={-5,-4,-3,-2,-1,0,1,2,3,4,5};
PropInt nZone(1,arZone,"Zone index",5); // index 5 is default
//int nZn=arZone.find(nZone);

String strLeftHand[]={T("Yes"),T("No")};
PropString prLH(3,strLeftHand,T("Show DimLine LeftHand"));
int nLeftHand =strLeftHand.find(prLH);

String strRightHand[]={T("Yes"),T("No")};
PropString prRH(4,strRightHand,T("Show DimLine RightHand"));
int nRightHand =strRightHand.find(prRH);

String strTopside[]={T("Yes"),T("No")};
PropString prTS(5,strTopside,T("Show DimLine Top Side"));
int nTopSide =strTopside.find(prTS);

String strBottomside[]={T("Yes"),T("No")};
PropString prBS(6,strTopside,T("Show DimLine Bottom Side"));
int nBottomSide =strBottomside.find(prBS);

PropDouble dOffset(0,300,T("Offset Dim Line"));


if (_bOnInsert) {
  
   _Pt0 = getPoint("Select upper left point of rectangle"); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);
showDialog();
  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(nColorIndex); // use color of entity for frame
dp.dimStyle(strDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight
double dCH = dp.textHeightForStyle("O",strDimStyle); // character height
double dCW =  dp.textLengthForStyle("OK",strDimStyle)/2; // character width

if (_bOnDebug) {
// draw the scriptname at insert point
dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

// do something for the last appended viewport only
if (_Viewport.length()==0)return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

// zone 0
Opening op[0];
op=el.opening();
if (op.length()==0)
	return;
	
for(int i=0;i<op.length();i++)
{
	//sheet with intersection
	Sheet shDef[0];
	Point3d ptBott[0];
	Point3d ptTop[0];
	Point3d ptLft[0];
	Point3d ptRght[0];
	
	Point3d ptBottZn[0];
	Point3d ptTopZn[0];
	Point3d ptLftZn[0];
	Point3d ptRghtZn[0];
	
	PLine plEnv=op[i].plShape();
	Point3d ptVertex[]=plEnv.vertexPoints(1);
	Point3d ptCtl;
	ptCtl.setToAverage(ptVertex);

	for(int j=0;j<ptVertex.length();j++)
	{
		if(abs(el.vecY().dotProduct(el.ptOrg()-ptVertex[j])) < abs(el.vecY().dotProduct(el.ptOrg()-ptCtl)))
			ptBott.append(ptVertex[j]);
		else
			ptTop.append(ptVertex[j]);
	}
	Line lnOrd(ptCtl,el.vecX());
	
	//ordering bottom points
	ptBott=lnOrd.orderPoints(ptBott,U(1));
		
	//ordering top points
	ptTop=lnOrd.orderPoints(ptTop,U(1));
		
	//ordering left points
	ptLft.append(ptBott[0]);  // bottom vertex
	ptLft.append(ptTop[0]);   // top vertex
	
	//ordering right points
	ptRght.append(ptBott[ptBott.length()-1]);  // bottom vertex
	ptRght.append(ptTop[ptTop.length()-1]);   // top vertex
	//bottom
	for(int b=0;b<ptBott.length()-1;b++)
	{
		Vector3d  vecXdim(ptBott[b+1]-ptBott[b]);
		Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
		
		DimLine diml(ptBott[b]+el.vecY()*dOffset, vecXdim,vecYDim);
		Dim dim(diml,ptBott,"<>","<>",_kDimDelta,_kDimNone );
		if(nBottomSide ==0)
		{
			dim.transformBy(ms2ps); // transfrom the dim from MS to PS
			dp.draw(dim);
		}
	}
		
	//top
	for(int b=0;b<ptTop.length()-1;b++)
	{
		Vector3d  vecXdim(ptTop[b+1]-ptTop[b]);
		Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
		
		DimLine diml(ptTop[b]-el.vecY()*dOffset, vecXdim,vecYDim);
		Dim dim(diml,ptTop,"<>","<>",_kDimDelta,_kDimNone );
		if(nTopSide ==0)
		{
			dim.transformBy(ms2ps); // transfrom the dim from MS to PS
			dp.draw(dim);
		}
	}
		
	//left
	for(int b=0;b<ptLft.length()-1;b++)
	{
		Vector3d  vecXdim(ptLft[0]-ptLft[1]);
		Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
		
		DimLine diml(ptLft[0]+el.vecX()*dOffset, vecXdim,vecYDim);
		Dim dim(diml,ptLft,"<>","<>",_kDimDelta,_kDimNone );
		if(nLeftHand ==0)
		{
			dim.transformBy(ms2ps); // transfrom the dim from MS to PS
			dp.draw(dim);
		}
	}
	
	//right
	for(int b=0;b<ptRght.length()-1;b++)
	{
		Vector3d  vecXdim(ptRght[1]-ptRght[0]);
		Vector3d  vecYDim=el.vecZ().crossProduct(vecXdim);
		
		DimLine diml(ptRght[0]-el.vecX()*dOffset, vecXdim,vecYDim);
		Dim dim(diml,ptRght,"<>","<>",_kDimDelta,_kDimNone );
		if(nRightHand==0)
		{
			dim.transformBy(ms2ps); // transfrom the dim from MS to PS
			dp.draw(dim);
		}
		
		Sheet shZone[]=el.sheet(nZone);
		if(shZone.length()==0)
		{
			continue;
		}
		//element profiles
		PlaneProfile pp=el.profNetto(nZone);
		PLine plEnv=el.plEnvelope();
		PlaneProfile ppPlEnv=(plEnv);
		int Res=ppPlEnv.subtractProfile(pp);  //pln profile just openings

		int k=ppPlEnv.numRings();
		PLine plRing[]=ppPlEnv.allRings();
		
		//opening body 	
		Body bdOp=op[i].realBody();
		Point3d ptCnt=bdOp.ptCen();
		//opening measures
		double dWid=op[i].width();
		double dHeig=op[i].height();
		//opening body modified
		Body bdOpBg (ptCnt, el.vecX(),el.vecY(),el.vecZ(),dWid+U(100),dHeig+U(100),U(700),0,0,0);
		
		for( int r=0;r<plRing.length();r++)
		{
			//ring body
			Body bdRing(plRing[r],el.vecZ(),U(0));
			Point3d ptCenRg=bdRing.ptCen();
							
			if (bdRing.hasIntersection(bdOpBg)) //body ring intersection with body opening modified
			{
				double dWidRng=abs(el.vecX().dotProduct(plRing[r].ptStart()-plRing[r].ptMid()));	
				double dHeigRng=abs(el.vecY().dotProduct(plRing[r].ptStart()-plRing[r].ptMid()));	
				
				//ring body
				Body bdZn(ptCenRg,el.vecX(),el.vecY(),el.vecZ(),dWidRng+U(0),dHeigRng+U(0),U(900),0,0,0);  //here 0
			
				//line intersection left side
				Line lnLft(ptBott[0],el.vecY());
				Point3d ptLftSd[]=bdZn.intersectPoints(lnLft);
				
				//line intersection right side					
				Line lnRgt(ptBott[ptBott.length()-1],el.vecY());
				Point3d ptRigthSd[]=bdZn.intersectPoints(lnRgt);
				
				//line intersection bottom side
				Line lnBott(ptBott[0],el.vecX());
				Point3d ptBottSd[]=bdZn.intersectPoints(lnBott);
				
				//line intersection top side
				Line lnTop(ptTop[0],el.vecX());
				Point3d ptTopSd[]=bdZn.intersectPoints(lnTop);
				int ban=0;     //if opening greater than element
				Point3d ptPrTLR[0];
				if(ptTopSd.length()==0)
				{
					Line lnTopOp(ptCenRg+el.vecY()*((dHeigRng/2)+U(0)),el.vecX());  //here 0
					ptTopSd.append(bdZn.intersectPoints(lnTopOp));
				
					Plane plnPry(ptTopSd[0],el.vecY());
					ptPrTLR.append(plnPry.projectPoints(ptTop));
					ptPrTLR=lnTop.orderPoints(ptPrTLR);
					ban=1;
				}
				
				// left points  up/bott
				for(int k=0;k<ptLftSd.length();k++)
				{
					if(abs(el.vecY().dotProduct(el.ptOrg()-ptLftSd[k])) < abs(el.vecY().dotProduct(el.ptOrg()-ptCtl)))
						ptBottZn.append(ptLftSd[k]);
					else
						ptTopZn.append(ptLftSd[k]);
				}
				
				// right points  up/bott
				for(int k=0;k<ptRigthSd.length();k++)
				{
					if(abs(el.vecY().dotProduct(el.ptOrg()-ptRigthSd[k])) < abs(el.vecY().dotProduct(el.ptOrg()-ptCtl)))
						ptBottZn.append(ptRigthSd[k]);
					else
						ptTopZn.append(ptRigthSd[k]);
				}
				
				//top horizontal intersecction  left/right	
				for(int k=0;k<ptTopSd.length()-1;k++)
				{
					if(abs(el.vecX().dotProduct(el.ptOrg()-ptTopSd[k])) < abs(el.vecX().dotProduct(el.ptOrg()-ptTopSd[k+1])))
					{
						ptLftZn.append(ptTopSd[k]);
						ptRghtZn.append(ptTopSd[k+1]);
					}
					else
					{
						ptRghtZn.append(ptTopSd[k]);
						ptLftZn.append(ptTopSd[k+1]);
					}
				}
				
				//bottom horizontal intersecction  left/right		
				for(int k=0;k<ptBottSd.length()-1;k++)
				{
					if(abs(el.vecX().dotProduct(el.ptOrg()-ptBottSd[k])) < abs(el.vecX().dotProduct(el.ptOrg()-ptBottSd[k+1])))
					{
						ptLftZn.append(ptBottSd[k]);
						ptRghtZn.append(ptBottSd[k+1]);
					}
					else
					{
						ptRghtZn.append(ptBottSd[k]);
						ptLftZn.append(ptBottSd[k+1]);
					}
				}
				///TL
				Point3d ptTL[0];
				ptTL.append(ptTop[0]);
				ptTL.append(ptTopZn[0]);
				
				Vector3d vecTLX(	ptTop[0]-ptTopZn[0] );
				Vector3d vecTLY=	el.vecZ().crossProduct(vecTLX);
				DimLine dimlTL(ptTop[0]+el.vecX()*dOffset, vecTLX,vecTLY);
				Dim dimTL(dimlTL,ptTL,"<>","<>",_kDimDelta,_kDimNone );
				if(nLeftHand ==0)
				{
					dimTL.transformBy(ms2ps); // transfrom the dim from MS to PS
					dp.draw(dimTL);
				}
				///vertical lines
				
				//TR
				Point3d ptTR[0];
				ptTR.append(ptTop[1]);
				ptTR.append(ptTopZn[1]);
				
				Vector3d vecTRX(	ptTop[1]-ptTopZn[1] );
				Vector3d vecTRY=	el.vecZ().crossProduct(vecTRX);
				DimLine dimlTR(ptTop[1]-el.vecX()*dOffset, vecTRX,vecTRY);
				Dim dimTR(diml,ptTR,"<>","<>",_kDimDelta,_kDimNone );
				if(nRightHand==0)
				{
					dimTR.transformBy(ms2ps); // transfrom the dim from MS to PS
					dp.draw(dimTR);
				}
				
				//BL
				Point3d ptBL[0];
				ptBL.append(ptBott[0]);
				ptBL.append(ptBottZn[0]);
				
				Vector3d vecBLX(	ptBottZn[0]-ptBott[0] );
				Vector3d vecBLY=	el.vecZ().crossProduct(vecBLX);
				DimLine dimlBL(ptBott[0]+el.vecX()*dOffset, vecBLX,vecBLY);
				Dim dimBL(dimlBL,ptBL,"<>","<>",_kDimDelta,_kDimNone );
				if(nLeftHand ==0)
				{
					dimBL.transformBy(ms2ps); // transfrom the dim from MS to PS
					dp.draw(dimBL);
				}
					
				//BR
				Point3d ptBR[0];
				ptBR.append(ptBott[1]);
				ptBR.append(ptBottZn[1]);
				
				Vector3d vecBRX(ptBott[1] -ptBottZn[1]);
				Vector3d vecBRY=el.vecZ().crossProduct(vecBRX);
				DimLine dimlBR(ptBott[1]-el.vecX()*dOffset, vecBRX,vecBRY);
				Dim dimBR(dimlBR,ptBR,"<>","<>",_kDimDelta,_kDimNone );
				if(nRightHand==0)
				{
					dimBR.transformBy(ms2ps); // transfrom the dim from MS to PS
					dp.draw(dimBR);
				}
					
				////lateral lines
				//LT
				if(ban==0)
				{
					Point3d ptLT[0];
					ptLT.append(ptTop[0]);
					ptLT.append(ptLftZn[0]);
				
					Vector3d vecLTX(ptTop[0] -ptLftZn[0]);
					Vector3d vecLTY=el.vecZ().crossProduct(vecLTX);
					DimLine dimlLT(ptTop[0]-el.vecY()*dOffset, vecLTX,vecLTY);
					Dim dimLT(dimlLT,ptLT,"<>","<>",_kDimDelta,_kDimNone );
					if(nTopSide ==0)
					{
						dimLT.transformBy(ms2ps); // transfrom the dim from MS to PS
						dp.draw(dimLT);
					}
				}
				
				else
				{
					Point3d ptLT[0];
					ptLT.append(ptPrTLR[0]);
					ptLT.append(ptLftZn[0]);
				
					Vector3d vecLTX(ptPrTLR[0] -ptLftZn[0]);
					Vector3d vecLTY=el.vecZ().crossProduct(vecLTX);
					DimLine dimlLT(ptPrTLR[0]-el.vecY()*dOffset, vecLTX,vecLTY);
					Dim dimLT(dimlLT,ptLT,"<>","<>",_kDimDelta,_kDimNone );
					if(nTopSide ==0)
					{
						dimLT.transformBy(ms2ps); // transfrom the dim from MS to PS
						dp.draw(dimLT);
					}
				}

				//LB
				Point3d ptLB[0];
				ptLB.append(ptBott[0]);
				ptLB.append(ptLftZn[1]);
				
				Vector3d vecLBX(ptBott[0] -ptLftZn[1]);
				Vector3d vecLBY=el.vecZ().crossProduct(vecLBX);
				DimLine dimlLB(ptBott[0]+el.vecY()*dOffset, vecLBX,vecLBY);
				Dim dimLB(dimlLB,ptLB,"<>","<>",_kDimDelta,_kDimNone );
				if(nBottomSide ==0)
				{
					dimLB.transformBy(ms2ps); // transfrom the dim from MS to PS
					dp.draw(dimLB);
				}
				
				//RT
				if(ban==0)
				{
					Point3d ptRT[0];
					ptRT.append(ptTop[1]);
					ptRT.append(ptRghtZn[0]);
				
					Vector3d vecRTX(ptRghtZn[0]-ptTop[1] );
					Vector3d vecRTY=el.vecZ().crossProduct(vecRTX);
					DimLine dimlRT(ptTop[1]-el.vecY()*dOffset, vecRTX,vecRTY);
					Dim dimRT(dimlRT,ptRT,"<>","<>",_kDimDelta,_kDimNone );
					if(nTopSide ==0)
					{
						dimRT.transformBy(ms2ps); // transfrom the dim from MS to PS
						dp.draw(dimRT);
					}
				}
				else
				{
					Point3d ptRT[0];
					ptRT.append(ptPrTLR[1]);
					ptRT.append(ptRghtZn[0]);
				
					Vector3d vecRTX(ptRghtZn[0]-ptPrTLR[1] );
					Vector3d vecRTY=el.vecZ().crossProduct(vecRTX);
					DimLine dimlRT(ptPrTLR[1]-el.vecY()*dOffset, vecRTX,vecRTY);
					Dim dimRT(dimlRT,ptRT,"<>","<>",_kDimDelta,_kDimNone );
					if(nTopSide ==0)
					{
						dimRT.transformBy(ms2ps); // transfrom the dim from MS to PS
						dp.draw(dimRT);
					}
				}
				
				//RB
				Point3d ptRB[0];
				ptRB.append(ptBott[1]);
				ptRB.append(ptRghtZn[1]);
				
				Vector3d vecRBX(ptRghtZn[1]-ptBott[1] );
				Vector3d vecRBY=el.vecZ().crossProduct(vecRBX);
				DimLine dimlRB(ptBott[1]+el.vecY()*dOffset, vecRBX,vecRBY);
				Dim dimRB(dimlRB,ptRB,"<>","<>",_kDimDelta,_kDimNone );
				if(nBottomSide ==0)
				{
					dimRB.transformBy(ms2ps); // transfrom the dim from MS to PS
					dp.draw(dimRB);
				}
			}
		}
	}
}

				
				

#End
#BeginThumbnail

#End
