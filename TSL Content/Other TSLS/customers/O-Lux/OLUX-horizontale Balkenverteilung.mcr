#Version 7
#BeginDescription
erzeugt eine horizontale Balkenverteilung in einem HRB-Element.
Es sind verschiedene Verteilungsmodi und Ausschnitssvarianten verfügbar.
Die Bauteile werden an Öffnungsausschnitten zum der Öffnung näher 
gelegenen Bauteil  gestreckt (Annahme einfacher Öffnungsrahmen)

Version 1.4   26.06.2007   th@hsbCAD.de
   - hsbDachelemente werden unterstützt
Version 1.3   23.05.2007   th@hsbCAD.de
   - neue Optionen um vertikale Füllhölzer zu ergänzen
Version 1.2   05.04.2007   th@hsbCAD.de
   - bugFix doppelte Bauteile bei bestimmten Verteilungssituationen
   - bugFix Erkennung Verteilungsbereich bei großen Öffnungen
Version 1.1   05.04.2007   th@hsbCAD.de
   - bugFix gleichmäßige Verteilung
Version 1.0   04.04.2007   th@hsbCAD.de






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  GLOE-horizontale Balkenverteilung
// Description	: 	creates horizontal distribution in zone 0
// Author		: 		th@hsbCAD.de
// Date			: 	04.04.2007
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 05.04.07	th@hsbCAD.de	bugfix even distribution
// 05.04.07	th@hsbCAD.de	bugfix distribution detection, bugfix duplicate beams
// 26.06.07	th@hsbCAD.de	hsbRoofElements supported
//
// COPYRIGHT
//  ---------
//  Copyright (C) 2007 by th
//  hsb SYSTEMS gmbh
//  Germany
//
//  The program may be used and/or copied only with the written
//  permission from hsb SYSTEMS gmbh., or in accordance with
//  the terms and conditions stipulated in the agreement/contract
//  under which the program has been supplied.
//
//  All rights reserved.
// #########################################################################
	int nDebug = false;


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	
	PropDouble dMod0(0, 0, T("Module bottom field (0=even distribution)"));
	PropDouble dMod1(1, 0, "   " + T("Module inbetween fields (0= quantify fields)"));
	PropDouble dMod2(2, 0, "   " + T("Module top field (0=even distribution)"));
	PropDouble dWidth(3, U(80), "   " + T("Width"));
	dWidth.setDescription(T("Sets the width of the horizontal beams"));
	PropInt nColor(1, 32, "   " + T("Color"));
	PropString sMat(1, "", "   " + T("Material"));	
	PropString sLab(2, "", "   " + T("Label"));	
	PropInt nQty(0, 0, "   " + T("Qty fields (0=declare inbetween module)"));
	
	PropDouble dMod0V(4, 0, T("Module left field (0=even distribution)"));
	PropDouble dMod1V(5, 0, "   " + T("Module inbetween vertical fields (0= quantify fields)"));
	PropDouble dMod2V(6, 0, "   " + T("Module right field (0=even distribution)"));
	PropDouble dWidthV(7, U(80), "   " + T("Width") + " " + T("vertical beams"));
	dWidthV.setDescription("   " + T("Sets the width of the vertical beams"));
	PropInt nColorV(3, 32, "   " + T("Color") + " " + T("vertical beams"));
	PropString sMatV(3, "", "   " + T("Material") + " " + T("vertical beams"));	
	PropString sLabV(4, "", "   " + T("Label") + " " + T("vertical beams"));	
	PropInt nQtyV(2, 0, "   " + T("Qty vertical fields (0=declare inbetween module)"));		
	

	int nArOp [] = {_kNoOpening, _kOpening, _kWindow, _kDoor, _kAssembly,5};
	String sArCut[] ={T("|No cuts|"),T("|Opening|"),T("|Window|"),T("|Door|"),T("|Window assembly|"), T("|All types|")};
	PropString sCut(0, sArCut, T("Cut at"));


// on insert
	if (_bOnInsert){
		showDialog();
		
		// selection of element		
		PrEntity ssEl(T("Select Element(s)"), ElementWallSF());
		ssEl.addAllowedClass(ElementRoof());
		while (ssEl.go()) {
			Element el[] = ssEl.elementSet();
			if (el.length()==0) break;

			// declare TSL Props
			TslInst tsl;
			Vector3d vUcsX;
			Vector3d vUcsY;
			Beam lstBeams[0];
			Element lstEnts[1];
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			Map mapTsl;
		
			// remove comments and add properties with correct enumeration
			//lstPoints.append(ptYourPoint);
			lstPropInt.append(nQty);
			lstPropInt.append(nColor);
			lstPropDouble.append(dMod0);
			lstPropDouble.append(dMod1);
			lstPropDouble.append(dMod2);
			lstPropDouble.append(dWidth);		
			lstPropString.append(sCut);
			lstPropString.append(sMat);
			lstPropString.append(sLab);				

			lstPropInt.append(nQtyV);
			lstPropInt.append(nColorV);
			lstPropDouble.append(dMod0V);
			lstPropDouble.append(dMod1V);
			lstPropDouble.append(dMod2V);
			lstPropDouble.append(dWidthV);		
			lstPropString.append(sMatV);
			lstPropString.append(sLabV);				


			// create tsl for every selected element
			for (int e = 0; e < el.length(); e++)
			{	
				lstEnts[0] = el[e];
				vUcsX = el[e].vecX();
				vUcsY = el[e].vecY();
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); 		
			}
		}// do while
		// erase the caller instance
		eraseInstance();
		return;
	}
// end on insert____________________________________________________________________________________

// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	

// display
	Display dp(1);
	dp.draw(scriptName(),ptOrg, vx, vy, 0,0);
	
// get and erase studs
	Beam bm[0];
	bm = el.beam();
	
// pause until beams are found
	if (bm.length() < 1)
	{
		_Entity.append(el);
		setDependencyOnEntity(_Entity[0]);
		return;	
	}
	for (int i = 0; i < bm.length(); i++)
	{
		String sId = bm[i].hsbId();
		if (sId == "99" || sId == "105" || sId == "114")
			bm[i].dbErase();
		//reportNotice("\n" +bm[i].hsbId() + "//" + _BeamTypes[bm[i].type()]);
	}

	
// get frame as pp, merge small gaps
	PlaneProfile pp;
	for (int i = 0; i < bm.length(); i++)
	{
		PlaneProfile ppBm = bm[i].envelopeBody().shadowProfile(Plane(ptOrg, vz));
		//ppBm.shrink(-U(5));
		//ppBm.vis(i);
		if (pp.area() < U(10))
			pp = ppBm;
		else
			pp.unionWith(ppBm);	
		//pp.vis(2);
	}	
	//pp.shrink(U(5));	
	//pp.vis(5);

// collect openings
	Opening op[] = el.opening();

	
// get all rings, identify largest opening as distribution reference
	PLine pl[] = pp.allRings();
	int nIsOp[] = pp.ringIsOpening();
	PLine plRef;
	double dMaxArea;
	Point3d ptH[0];
	for (int i = 0; i < pl.length(); i++)
	{
		PlaneProfile pp1(pl[i]);
		LineSeg lsH = pp1.extentInDir(vx);
		
		// check if the ring is an opening of the element
		int bOk = TRUE;
		for (int o = 0; o < op.length(); o++)
		{
			
			PlaneProfile pp2(op[o].plShape());
			LineSeg lsOp = pp2.extentInDir(vx);
			if (nIsOp[i])
			{
				lsOp.vis(o);
				//pp1.extentInDir(-vy).vis(i);
				if (pp1.pointInProfile(lsOp.ptMid()) == _kPointInProfile)
					bOk = false;	
					
									
			}

		}
		
		if (nIsOp[i] && pl[i].area() > dMaxArea && bOk)
		{
			dMaxArea = 	pl[i].area();
			plRef = pl[i];
			// collect extreme points of this ring
			ptH.append(lsH.ptStart());
			ptH.append(lsH.ptEnd());
		}
	}
	
//break
	if (plRef.area()< U(10)*U(10))
		return;
		
	//plRef.vis(222);
	
// identify vertical distribution points
	Point3d pt[] = plRef.vertexPoints(TRUE);
	Line ln(ptOrg, vy);
	pt = ln.orderPoints(pt);
	pt = ln.projectPoints(pt);
	if (pt.length() < 2)
		return;
	Point3d ptStart, ptEnd;
	ptStart = pt[0];
	ptEnd = pt[pt.length()-1];
	//ptStart.vis(0);
	//ptEnd.vis(0);	

// identify horizontal distribution points
	//for (int i = 0; i < ptH.length(); i++)
	//	ptH[i].vis(i);
	Point3d ptHSorted[] = Line(ptOrg,vx).orderPoints(ptH);	
	Point3d ptStartH, ptEndH;
	ptStartH = ptHSorted[0];
	ptEndH = ptHSorted[ptHSorted.length()-1];
	if (vy.dotProduct(ptStartH- ptEndH)>0)
		ptStartH.transformBy(vy * vy.dotProduct(ptEndH- ptStartH));
	else
		ptEndH.transformBy(vy * vy.dotProduct(ptStartH- ptEndH));	
	ptStartH.vis(2);
	ptEndH.vis(2);		
	
	
// get element length
	LineSeg lsEl = el.segmentMinMax();
	double dElL = abs(vx.dotProduct(lsEl.ptStart() - lsEl.ptEnd()));
	
// calculate desired fields
	double dHH = vy.dotProduct(ptEnd-ptStart);	
	Point3d ptDist[0];
	if (nQty > 0)
	{
		double dAllBm;
		int nRelevantQty = nQty;
		Point3d ptDistStart = ptStart;
		double dDist = dHH;
		if (dMod0 > 0)
		{
			nRelevantQty--;
			ptDist.append(ptStart + vy * dMod0);
			ptDistStart = ptDist[0];
			dAllBm += dWidth;
			dHH -= dMod0;	
		} 	
		if (dMod2 > 0)
		{
			dAllBm += dWidth;
			nRelevantQty--;
			dHH -= (dMod2+dWidth);				
		} 			

		dDist = (dHH - dAllBm - (nRelevantQty-1) * dWidth)/nRelevantQty;
		
		for (int i = 0; i < nRelevantQty-1; i++)
		{
			if (ptDist.length()>0)
				ptDistStart.transformBy(vy * (dDist+ dWidth));
			else
				ptDistStart.transformBy(vy * (dDist));			
			ptDist.append(ptDistStart);	
		}
		if (dMod2 > 0)
			ptDist.append(ptEnd - vy * (dMod2+dWidth));	 		
	}
	// fixed distribution
	else if (dMod1 > 0)
	{	
		double dAllBm;
		int nRelevantQty;
		Point3d ptDistStart = ptStart;
		if (dMod0 > 0)
		{
			ptDist.append(ptStart + vy * dMod0);
			ptDistStart = ptDist[0];
			dAllBm += dWidth;
			dHH -= dMod0;				
		} 			
		if (dMod2 > 0)
		{
			dAllBm += dWidth;
			dHH -= (dMod2+dWidth);				
		} 	
		double dRelevantQty = dHH/(dMod1+dWidth);		
		nRelevantQty = dHH/(dMod1+dWidth);
		for (int i = 0; i < nRelevantQty; i++)
		{
			ptDistStart.transformBy(vy * (dMod1+ dWidth));
			ptDist.append(ptDistStart);	
		}
				
		if (dMod2 > 0)
		{
			Point3d  ptTmp = ptEnd - vy * (dMod2+dWidth);
			if (abs(vy.dotProduct(ptTmp - ptDist[ptDist.length()-1])> 0.5 * dWidth))
				ptDist.append(ptTmp);	 
		}		
		
	}	
	else
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect user input.") + "\n" + 
		T("You must determine the quantity of field or the fixed distribution offset.") + "\n" + 
		T("Tool will be deleted.") + "\n" +
		"*****************************************************************");
		eraseInstance();
		return;			
	}
	
// identify openings
	int nCut = sArCut.find(sCut);
	PlaneProfile ppOp;
	for (int i = 0; i < op.length(); i++)
	{
		int nOpType = op[i].openingType();
		if (nCut == 5 || nOpType ==nArOp[nCut])
		{
			if (ppOp.area() < U(10)*U(10))
				ppOp = PlaneProfile(op[i].plShape());
			else
				ppOp.unionWith(PlaneProfile(op[i].plShape()));		
		}
	}	

	PlaneProfile ppEl = PlaneProfile(el.plEnvelope());
	ppEl.subtractProfile(ppOp);
	ppEl.shrink(U(120));
	ppEl.shrink(-U(120));
	ppEl.intersectWith(pp);
	ppEl.vis(122);


	//dp.draw(ppEl,_kDrawFilled);
	//reportNotice("\nvertical dists " + ptDist.length());
	
	//Loop distribution points
	for (int i = 0; i < ptDist.length(); i++)
	{
		ptDist[i].vis(i);
		// collect intersection points with each ring of ppEl
		Point3d ptX[0];
		PLine plEl[] = ppEl.allRings();
		int nIsElOp[] =  ppEl.ringIsOpening();
		Line ln(ptDist[i], vx);
		for (int j = 0; j < plEl.length(); j++)
		{
			// append only interior rings = opening rings
			if (nIsElOp[j])
			{
				Point3d pts[] = plEl[j].intersectPoints(ln);
				ptX.append(pts);
			}	
		}
		
		PLine plRec(vz);
		Beam bmNew;

		for (int j = 0; j < ptX.length(); j = j+2)
		{			
			Point3d ptCen = (ptX[j]+ptX[j+1])/2;
			if (ppOp.pointInProfile(ptCen)==0)
				continue;
			plRec.createRectangle(LineSeg(ptX[j], ptX[j+1] + vy * dWidth), vx, vy);
			Body bd(plRec, -vz * el.dBeamWidth(),1);
			bd.vis(j);	
			
			if (!nDebug && dWidth>0 && vx.dotProduct(ptX[j+1]-ptX[j])>0 )
			{
				bmNew.dbCreate(ptX[j]  , vx, vz, vy, vx.dotProduct(ptX[j+1]-ptX[j]), el.dBeamWidth(),dWidth, 1,-1,1);
				bmNew.setMaterial(sMat);
				bmNew.setLabel(sLab);
				bmNew.setColor(nColor);						
				Body bdNew = bmNew.realBody();
				Beam bmInt[0];
				for (int b = 0; b < bm.length(); b++)
					if (bdNew.hasIntersection(bm[b].envelopeBody()))
						bmInt.append(bm[b]);

				//reportNotice("\ncreate in loop i: " + i + " j = " + j);
				bmInt = vx.filterBeamsPerpendicularSort(bmInt);
				if (bmInt.length() > 0)	bmNew.stretchDynamicTo(bmInt[0]);
				if (bmInt.length() > 1)	bmNew.stretchDynamicTo(bmInt[bmInt.length()-1]);
				bmNew.assignToElementGroup(el,TRUE, 0,'Z');
				bm.append(bmNew);
			}
		}
		
		
		//ptDist[i].vis(i);
	}	


// horizontal distribution____________________________________________________________________________________________
	Point3d ptDistV[0];
	Point3d pt1 = ptStartH,pt2=ptEndH - vy * vy.dotProduct(ptEndH -ptStartH );
	double dAllBmV;
	double dWW = vx.dotProduct(pt2-pt1);
// element distr. 
	// fixed width
//	else
//	{
		int nRelevantQty;
		Point3d ptDistStart = pt1;
		
		// num fields
		if (nQtyV>0)
		{
			nRelevantQty = nQtyV;
			double dDist = dWW;
			if (dMod0V > 0)
			{
				nRelevantQty--;
				ptDistV.append(pt1 + vx * dMod0V);
				ptDistStart = ptDistV[0];
				dAllBmV += dWidthV;
				dWW -= dMod0V;	
			}
			if (dMod2V > 0)
			{
				dAllBmV+= dWidthV;
				nRelevantQty--;
				dWW -= (dMod2V+dWidthV);				
			} 			

			if (nRelevantQty>0)
				dDist = (dWW - dAllBmV - (nRelevantQty-1) * dWidthV)/nRelevantQty;
	
			for (int r = 0; r < nRelevantQty-1; r++)
			{
				if (ptDistV.length()>0)
					ptDistStart.transformBy(vx * (dDist+ dWidthV));
				else
					ptDistStart.transformBy(vx * (dDist));			
				ptDistV.append(ptDistStart);	
			}
			if (dMod2V > 0)
				ptDistV.append(pt2- vx * (dMod2V+dWidthV));	 	 		
		}
		//fixed		
		else
		{
			if (dMod0V > 0)
			{
				ptDistV.append(pt1 + vx * dMod0V);
				ptDistStart = ptDistV[0];
				dAllBmV += dWidthV;
				dWW -= dMod0V;	
			} 			
			if (dMod2 > 0)
			{
				dAllBmV += dWidthV;
				dWW -= (dMod2V+dWidthV);	
			} 	
			if (dMod1V+dWidthV != 0 && nRelevantQty == 0)
				nRelevantQty = dWW /(dMod1V+dWidthV);

			for (int r = 0; r < nRelevantQty; r++)
			{
				ptDistStart.transformBy(vx * (dMod1V+ dWidthV));
				ptDistV.append(ptDistStart);	
			}
		
			if (dMod2V > 0)
			{
				Point3d  ptTmp = pt2 - vx * (dMod2V+dWidthV);
				if (ptDistV.length()>0)
					if (abs(vx.dotProduct(ptTmp - ptDistV[ptDistV.length()-1])> 0.5 * dWidthV))
						ptDistV.append(ptTmp);	 
			}	
		}


	PLine pl2[] = ppEl.allRings();
	int nIsOp2[] = ppEl.ringIsOpening();
	
	
	for (int p = 0; p < ptDistV.length(); p++)
	{
		ptDistV[p].vis(p);
		for (int i = 0; i < pl2.length(); i++)
		{
			PlaneProfile pp1(pl2[i]);
			if (nIsOp2[i])
			{
				Point3d ptX[] = pl2[i].intersectPoints(ptDistV[p], vy);	
				for (int x = 0; x < ptX.length(); x = x+2)
				{	
					Point3d ptCen= (ptX[x] + ptX[x+1])/2;
					if (pp1.pointInProfile(ptCen) == 0 && !ppOp.pointInProfile(ptCen) == 0)
					{
						PLine plRec(vz);
						plRec.createRectangle(LineSeg(ptX[x], ptX[x+1] + vx * dWidthV), vx, vy);
						Body bd(plRec, -vz * el.dBeamWidth(),1);
						bd.vis(i);
						ptCen.vis(p);
						
						
						if (!nDebug && dWidthV>0 && vy.dotProduct(ptX[x+1]-ptX[x])>0 )//
						{
							Beam bmNew;
							bmNew.dbCreate(ptX[x]  , vy, vz, vx, vy.dotProduct(ptX[x+1]-ptX[x]), el.dBeamWidth(),dWidthV, 1,-1,1);
							bmNew.setMaterial(sMatV);
							bmNew.setLabel(sLabV);
							bmNew.setColor(nColorV);						
							bmNew.assignToElementGroup(el,TRUE, 0,'Z');
							
							// get all intersecting or touching
							Beam bmCaps[0], bmSplit;
							Body bdInt(ptX[x]-vy *0.5 *dWidthV  , vy, vz, vx, vy.dotProduct(ptX[x+1]-ptX[x]) + dWidthV, el.dBeamWidth(),dWidthV, 1,-1,1);
							//bdInt.vis(8);
							Point3d ptInt[0];
							for (int b = 0 ; b < bm.length(); b++)
								if (bm[b].realBody().hasIntersection(bdInt) && !bm[b].vecX().isParallelTo(vy))
								{
									ptInt.append(Line(ptX[x], vy).intersect(Plane(bm[b].ptCen(),bm[b].vecD(vy)),0));
									bmCaps.append(bm[b]);	
								}
								
							// sort bmCaps
							for (int b = 0 ; b < bmCaps.length(); b++)	
							{
								for (int c = 0 ; c < bmCaps.length()-1; c++)	
								{
									Beam bmAux;
									Point3d ptAux;
									double dDist0 = vy.dotProduct(ptInt[c] - ptOrg);
									double dDist1 = vy.dotProduct(ptInt[c+1] - ptOrg);
									if (dDist0 > dDist1)
									{
										bmAux = bmCaps[c];
										bmCaps[c] = bmCaps[c+1];
										bmCaps[c+1] = bmAux;
										
										ptAux= ptInt[c];
										ptInt[c] = ptInt[c+1];
										ptInt[c+1] = ptAux;
									}
								}
							}	

							if (bmCaps.length()>1)
							{
								bmNew.stretchDynamicTo(bmCaps[0]);
								bmNew.stretchDynamicTo(bmCaps[bmCaps.length()-1]);	
							}

							for (int b = 0 ; b < bmCaps.length(); b++)
							{
								bmNew.stretchDynamicTo(bmCaps[b]);
								if (b < bmCaps.length()-2)
								{
									bmSplit = bmNew.dbSplit(bmCaps[b+1].ptCen(),bmCaps[b+1].ptCen());
									bmNew.stretchDynamicTo(bmCaps[b+1]);
								}
								bmNew = bmSplit;
							}
						}	// endif create beam	
					}// end in valid profile
				}
			}
		}
	}
// horizontal distribution____________________________________________________________________________________________
// single distr. in every field
// ***********remove spanning comment
/*	PLine pl2[] = ppEl.allRings();
	int nIsOp2[] = ppEl.ringIsOpening();
	Point3d ptDistV[0];
	for (int i = 0; i < pl2.length(); i++)
	{
		PlaneProfile pp1(pl2[i]);
		LineSeg lsH = pp1.extentInDir(vx);
		Point3d pt1 = lsH.ptStart(),pt2=lsH.ptEnd() - vy * vy.dotProduct(lsH.ptEnd()-lsH.ptStart());
		
		
		double dAllBmV;
		double dHH = vx.dotProduct(pt2-pt1);
		if (nIsOp2[i] && dHH-dWidthV>= (dMod0V))
		{
			double dAllBm;	
			// num fields
			if (nQtyV>0)
			{
				int nRelevantQty = nQtyV;
				Point3d ptDistStart = pt1;
				double dDist = dHH;
				if (dMod0V > 0)
				{
					nRelevantQty--;
					ptDistV.append(pt1 + vx * dMod0V);
					ptDistStart = ptDistV[0];
					dAllBm += dWidthV;
					dHH -= dMod0V;	
				}
				if (dMod2V > 0)
				{
					dAllBm += dWidth;
					nRelevantQty--;
					dHH -= (dMod2+dWidth);				
				} 			

				if (nRelevantQty>0)
					dDist = (dHH - dAllBm - (nRelevantQty-1) * dWidthV)/nRelevantQty;
	
				for (int r = 0; r < nRelevantQty-1; r++)
				{
					if (ptDistV.length()>0)
						ptDistStart.transformBy(vx * (dDist+ dWidthV));
					else
						ptDistStart.transformBy(vx * (dDist));			
					ptDistV.append(ptDistStart);	
				}
				if (dMod2V > 0)
					ptDistV.append(pt2- vx * (dMod2V+dWidthV));	 	
	
		 		
			}
			// fixed width
			else
			{
				int nRelevantQty;
				Point3d ptDistStart = pt1;
				if (dMod0V > 0)
				{
					ptDistV.append(pt1 + vx * dMod0V);
					ptDistStart = ptDistV[0];
					dAllBmV += dWidthV;
					dHH -= dMod0V;				
				} 			
				if (dMod2 > 0)
				{
					dAllBmV += dWidthV;
					dHH -= (dMod2V+dWidthV);				
				} 	
				double dRelevantQty = dHH/(dMod1V+dWidthV);		
				nRelevantQty = dHH/(dMod1V+dWidthV);
				for (int r = 0; r < nRelevantQty; r++)
				{
					ptDistStart.transformBy(vx * (dMod1V+ dWidthV));
					ptDistV.append(ptDistStart);	
				}
				
				if (dMod2V > 0)
				{
					Point3d  ptTmp = pt2 - vx * (dMod2V+dWidthV) - vy * vy.dotProduct(pt2-pt1);
					if (ptDistV.length()>0)
						if (abs(vx.dotProduct(ptTmp - ptDistV[ptDistV.length()-1])> 0.5 * dWidthV))
							ptDistV.append(ptTmp);	 
				}	
			}
		
			for (int p = 0; p < ptDistV.length(); p++)
			{
				Beam bmNew;
				
				Point3d ptX[] = pl2[i].intersectPoints(ptDistV[p], vy);	
				for (int q = 0; q < ptX.length(); q = q+2)
				{
					if (ptX.length()<q)
						continue;
						
						
					Point3d ptCen = (ptX[q]+ptX[q+1])/2;
					
					if (pp1.pointInProfile(ptCen) == 0 && !ppOp.pointInProfile(ptCen) == 0)
					{
						ptCen.vis(i);
						PLine plRec(vz);
						plRec.createRectangle(LineSeg(ptX[q], ptX[q+1] + vx * dWidthV), vx, vy);
						Body bd(plRec, -vz * el.dBeamWidth(),1);
						bd.vis(i);
						
						if (!nDebug)
						{
							bmNew.dbCreate(ptX[q]  , vy, vz, vx, vy.dotProduct(ptX[q+1]-ptX[q]), el.dBeamWidth(),dWidthV, 1,-1,1);
							bmNew.setMaterial(sMatV);
							bmNew.setLabel(sLabV);
							bmNew.setColor(nColorV);						
							Body bdNew = bmNew.realBody();
							Beam bmInt[0];
							//for (int j = 0; j < bm.length(); j++)
							//	if (bdNew.hasIntersection(bm[j].envelopeBody()))
							//		bmInt.append(bm[j]);

							//reportNotice("\n"+bmInt.length());
							//bmInt = vx.filterBeamsPerpendicularSort(bmInt);
							//if (bmInt.length() > 0)	bmNew.stretchDynamicTo(bmInt[0]);
							//if (bmInt.length() > 1)	bmNew.stretchDynamicTo(bmInt[bmInt.length()-1]);
							bmNew.assignToElementGroup(el,TRUE, 0,'Z');
						}					
						

					}// endif pointInProf
				}	// next q
			}// next p			
		}
	}
*/

// debug mode
	if (!nDebug)
		eraseInstance();
		

	
	
	
	
	

	







#End
#BeginThumbnail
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
7H`*`"@`H`*`"@`H`*`"@`H`*`"@#_]D`
`



#End
