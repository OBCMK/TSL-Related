#Version 7
#BeginDescription
Version 1.7   23.04.2007   th@hsbCAD.de
   - bugFix Trapezfenstererkennung
Version 1.6   07.06.2006   th@hsbCAD.de
   - bugFix
Version 1.5   07.06.2006   th@hsbCAD.de
   - Sägelinien in Zone 2 werden ohne Überschnitt ausgeführt
Version 1.4   06.06.2006   th@hsbCAD.de
   - neue Optionen 'Bearbeitung unten'
   - neues Kontextmenü 'Benutzerdefiniert -> CNC Bearbeitungen'
   - neue Optionen für die Tiefendefinitionen der Eckfräsungen
Version 1.3   18.05.2006   th@hsbCAD.de
   - bugFix Parameterzuordnung
   - bugFix CNC Linien Viertelrund
Version 1.2   09.05.2006   th@hsbCAD.de
   - bugFix Tiefe
Version 1.1   08.05.2006   th@hsbCAD.de
   - neue Eigenschaft 'Tiefe Bearbeitungszone' steuert die Tiefe der gewählten Zonen
   - eine Leereingabe wird automatisch auf die Stärke der Zone gesetzt
Version 1.0   03.05.2006   th@hsbCAD.de
   - Sonderformen 'Vertikal Halbrund' werden unterstützt
   - Öffnungsdefinitionen ohne Bearbeitungszonen werden gelöscht






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	String sType[] = {T("squared"), T("round"), T("halfround"), T("quarter"), T("ellipsis"), T("arc"), T("gothic"), T("triangle"), 
		T("triangle90"), T("pentagon"), T("octagon"), T("hexagon"), T("trapezoid") , T("Vert. Half Round") + " " + T("Left"),T("Vert. Half Round") + " " + T("Right")};
			
	String sArSpecialStyle[] = {T("None"), sType[13], sType[14]};
	PropString sSpecialStyle(1,sArSpecialStyle,T("Special Opening Style"));

	PropString sToolZones(2, "", T("Tooling Zones") + " " + T("(Seperate by ';')"));
	PropString sToolDepth(6, "", T("Tooling Depth") + " " + T("(Seperate by ';')"));
	PropString sCornerMillTop(4, "", T("Corner Mill") + " " + T("Top") + " " + T("(Seperate by ';')"));
	PropString sCornerMillTopDepth(7, "", T("Depth") + " " + T("Corner Mill") + " " + T("Top") + " " + T("(Seperate by ';')"));	
	PropString sCornerMillBot(5, "", T("Corner Mill") + " " + T("Bottom") + " "  + T("(Seperate by ';')"));	
	PropString sCornerMillBotDepth(8, "", T("Depth") + " " + T("Corner Mill") + " " + T("Bottom") + " " + T("(Seperate by ';')"));	

	String sArNY[]={T("No"), T("Yes")};
	String sArBottomTool[]={T("Saw"), T("Mill"), T("Both"), T("None")};	
	PropString sBottomTool(3,sArBottomTool,T("Tool at Bottom"),1);
	
	PropDouble dL1(0, 0, T("Zone") + " 1" + " " + T("Left"));
	PropDouble dR1(1, 0, ("       ") + T("Right"));
	PropDouble dB1(2, 0, ("       ") + T("Bottom"));
	PropDouble dT1(3, 0, ("       ") +  T("Top"));			

	PropDouble dL2(4, 0, T("Zone") + " 2" + " " + T("Left"));
	PropDouble dR2(5, 0, ("       ") + T("Right"));
	PropDouble dB2(6, 0, ("       ") + T("Bottom"));
	PropDouble dT2(7, 0, ("       ") + T("Top"));	

	PropDouble dL3(8, 0, T("Zone") + " 3" + " " + T("Left"));
	PropDouble dR3(9, 0, ("       ") + T("Right"));
	PropDouble dB3(10, 0, ("       ") + T("Bottom"));
	PropDouble dT3(11, 0, ("       ") + T("Top"));

	PropDouble dL4(12, 0, T("Zone") + " 4" + " " + T("Left"));
	PropDouble dR4(13, 0, ("       ") + T("Right"));
	PropDouble dB4(14, 0, ("       ") + T("Bottom"));
	PropDouble dT4(15, 0, ("       ") + T("Top"));

	PropDouble dL5(16, 0, T("Zone") + " 5" + " " + T("Left"));
	PropDouble dR5(17, 0, ("       ") + T("Right"));
	PropDouble dB5(18, 0, ("       ") + T("Bottom"));
	PropDouble dT5(19, 0, ("       ") + T("Top"));
	
	PropDouble dL_1(20, 0, T("Zone") + " -1" + " " + T("Left"));
	PropDouble dR_1(21, 0, ("       ") + T("Right"));
	PropDouble dB_1(22, 0, ("       ") + T("Bottom"));
	PropDouble dT_1(23, 0, ("       ") + T("Top"));			

	PropDouble dL_2(24, 0, T("Zone") + " -2" + " " + T("Left"));
	PropDouble dR_2(25, 0, ("       ") + T("Right"));
	PropDouble dB_2(26, 0, ("       ") + T("Bottom"));
	PropDouble dT_2(27, 0, ("       ") + T("Top"));	

	PropDouble dL_3(28, 0, T("Zone") + " -3" + " " + T("Left"));
	PropDouble dR_3(29, 0, ("       ") + T("Right"));
	PropDouble dB_3(30, 0, ("       ") + T("Bottom"));
	PropDouble dT_3(31, 0, ("       ") + T("Top"));

	PropDouble dL_4(32, 0, T("Zone") + " -4" + " " + T("Left"));
	PropDouble dR_4(33, 0, ("       ") + T("Right"));
	PropDouble dB_4(34, 0, ("       ") + T("Bottom"));
	PropDouble dT_4(35, 0, ("       ") + T("Top"));

	PropDouble dL_5(36, 0, T("Zone") + " -5" + " " + T("Left"));
	PropDouble dR_5(37, 0, ("       ") + T("Right"));
	PropDouble dB_5(38, 0, ("       ") + T("Bottom"));
	PropDouble dT_5(39, 0, ("       ") + T("Top"));
	
	double dLAll[] = {dL_5, dL_4, dL_3, dL_2, dL_1, 0, dL1, dL2, dL3, dL4, dL5};
	double dRAll[] = {dR_5, dR_4, dR_3, dR_2, dR_1, 0, dR1, dR2, dR3, dR4, dR5};
	double dBAll[] = {dB_5, dB_4, dB_3, dB_2, dB_1, 0, dB1, dB2, dB3, dB4, dB5};
	double dTAll[] = {dT_5, dT_4, dT_3, dT_2, dT_1, 0, dT1, dT2, dT3, dT4, dT5};
	
							
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));
	
// bOnInsert
	if(_bOnInsert){
		_Opening.append(getOpening());
		showDialog();
		if (_Opening.length()<=0)
			return;
		Element el = _Opening[0].element();	
		if (!el.bIsValid()) return;
		_Element.append(el);
		
	}// end bOnInsert
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// add triggers
	String sTrigger[0];
	sTrigger = sArBottomTool;
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, T("CNC at Bottom") + ": " + sTrigger[i]);//T("Revision Opening") + ": " + 

// trigger:
	for (int i = 0; i < sTrigger.length(); i++)
		if (_bOnRecalc && _kExecuteKey==T("CNC at Bottom") + ": " + sTrigger[i]) 
			sBottomTool.set(sTrigger[i]);



// declare standards
	Opening op0 = _Opening[0];
	OpeningSF op = (OpeningSF)op0;
	Element el = _Element[0];	
	if (!el.bIsValid() || !op.bIsValid()) 
	{	
		reportNotice("\n" + T("Error caused by selection set.") + " " + T("No valid element or opening found."));
		eraseInstance();
		return;
	}

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d ptOrg;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
// assigning
	assignToElementGroup(el,true,0,'E');

// some ints
	int nSpecialStyle = sArSpecialStyle.find(sSpecialStyle);
	int nBottomTool = sArBottomTool.find(sBottomTool);
	int bOk = FALSE;

		
	// set the flags if tooling needed in this zone
	int bDoZn[11];
	double dDepthZn[11];
	for (int i = 0; i < 11; i++)
	{
		//dDepthZn[i] = el.zone(i-5).dH();
		String sToken = sToolZones.token(i, ";")	;
		int nZn = sToken.atoi();

		String sTokenDepth = sToolDepth.token(i, ";");	
		double dDepth = sTokenDepth.atof();			
		
		int nIndex = nZn + 5;
		if (nIndex != 5)
		{
			bDoZn[nIndex] = TRUE;
			if (dDepth != 0)
				dDepthZn[nIndex] = dDepth;
			else
				dDepthZn[nIndex] = el.zone(nZn).dH();
			bOk = TRUE;	
		}
	}
	

	if (!bOk)
	{
		eraseInstance();
		return;		
	}
	
	
// set the flags if top corner mill needed in this zone
	int bDoCornerTop[11];
	double dDepthTopZn[11];	
	for (int i = 0; i < 11; i++)
	{
		String sToken = sCornerMillTop.token(i, ";")	;
		int nZn = sToken.atoi();
		
		String sTokenDepth = sCornerMillTopDepth.token(i, ";");	
		double dDepth = sTokenDepth.atof();
				
		int nIndex = nZn + 5;
		if (nIndex != 5)
		{
			bDoCornerTop[nIndex] = TRUE;
			if (dDepth != 0)
				dDepthTopZn[nIndex] = dDepth;
			else
				dDepthTopZn[nIndex] = el.zone(nZn).dH();
	
		}
	}		

// set the flags if bottom corner mill needed in this zone
	int bDoCornerBot[11];
	double dDepthBotZn[11];		
	for (int i = 0; i < 11; i++)
	{
		String sToken = sCornerMillBot.token(i, ";")	;
		int nZn = sToken.atoi();
		
		
		String sTokenDepth = sCornerMillBotDepth.token(i, ";");	
		double dDepth = sTokenDepth.atof();
				
		int nIndex = nZn + 5;
		if (nIndex != 5)
		{
			bDoCornerBot[nIndex] = TRUE;
			if (dDepth != 0)
				dDepthBotZn[nIndex] = dDepth;
			else
				dDepthBotZn[nIndex] = el.zone(nZn).dH();	
		}		
	}	
	
	

	
// collect opening data
	_Pt0 = op.coordSys().ptOrg();

	PLine plOp = op.plShape(_Pt0);
	Point3d ptOp[] = plOp.vertexPoints(TRUE);
	int nNumPtOp = ptOp.length();
	Point3d ptOpMid;
	ptOpMid.setToAverage(ptOp);
	ptOpMid.vis(2);
	plOp.vis(4);
	setDependencyOnEntity(op);
	
	CoordSys csOp;
	Vector3d vxOp,vyOp,vzOp;
	csOp = op.coordSys();
	vxOp=csOp.vecX();
	vyOp=csOp.vecY();
	vzOp=csOp.vecZ();


// define side
	int bIsLeft = 1;
	if (ptOp.length() > 1)
		if(vx.dotProduct(ptOp[1] - _Pt0) < U(0.1))
			bIsLeft = 0;



// declare flag for swapping points due to drawing direction
	int nSwap = 1;
	if (!vx.isCodirectionalTo(vxOp))
		nSwap = -1;
	
	vx.vis(_Pt0, 1);
	vxOp.vis(_Pt0, 2);
		
	double dOpH, dOpW;
	dOpH = op.height();
	dOpW = op.width();		

// guess type from num of points and it's relative location
	int nType = -1;

	// ***special style selected***
	if (nSpecialStyle > 0) 
	{	
		if (dOpH != 2 * dOpW)// correct size if required
		{
			dOpH = dOpW * 2;
			op.setHeight(dOpH);
		}
		
		Display dpSpecial(nColor), dpSym(nColor);// display for vertical halfround
		PLine plSpecial(vz), plSym(vz);
		
		double dFrameThick = U(60);
		int nLR = 1;
		if (nSpecialStyle == 1)	 nType = 13;//vertical halfround left	
		else if (nSpecialStyle == 2)
		{
			nType = 14;//vertical halfround right
			nLR = -1;
		}
		if (nSwap == -1) _Pt0 = _Pt0 + nSwap *  vx * dOpW;// move_Pt0 to left side
		if (nLR == -1) _Pt0 = _Pt0 - nLR *  vx * dOpW;// move_Pt0 to other side
		
		plSpecial.addVertex(_Pt0);
		plSpecial.addVertex(_Pt0 + vy * dOpH, nLR);

		plSpecial.close();
		dpSpecial.draw(plSpecial);	
		PlaneProfile ppSpecial(plSpecial);
		ppSpecial.shrink(dFrameThick);
		dpSpecial.draw(ppSpecial);		
		
		plSym.addVertex(_Pt0 + nLR * vx * dFrameThick +vy * dFrameThick);
		plSym.addVertex(_Pt0 + vy * (0.5 * dOpH + dFrameThick) + nLR * vx * (dOpW-dFrameThick));
		plSym.addVertex(_Pt0 + vy * (dOpH-dFrameThick) + nLR * vx * dFrameThick);
		dpSym.draw(plSym);		
		
	}
	// ***round***
	else if (nNumPtOp == 2) 
		nType = 1;	
		
	//***triangle, right Triangle***		
	else if (nNumPtOp == 3)	
	{
		double dW0_2 = abs(vx.dotProduct(ptOp[2] - ptOp[0]));
		double dW1_2 = abs(vx.dotProduct(ptOp[2] - ptOp[1]));
		if (dW0_2 == dW1_2)
			nType = 7;
			
		// right triangle
		else
		{
			double dOpArea = (dOpW * dOpH)/2;
			if (dOpArea < plOp.area() + U(10) && dOpArea > plOp.area() - U(10))
				nType = 8;
			else
				nType = 3;	
		}
		if (nSwap == 1){ptOp.swap(0,1);	ptOp.swap(2,1);}				
		else if (nSwap == -1) ptOp.swap(2,1);				
		_Pt0 = ptOp[0];	
	}
	
	// ***rectangular, oval, trapezoid or rhomb***
	else if (nNumPtOp == 4) 
	{
		double dH0_3 = abs(vy.dotProduct(ptOp[3] - ptOp[0]));
		double dH1_2 = abs(vy.dotProduct(ptOp[2] - ptOp[1]));
		double dOrg_0 = abs(vy.dotProduct(_Pt0 - ptOp[0]));
		double dOrg_1 = abs(vy.dotProduct(_Pt0 - ptOp[1]));
		double dOrg_2 = abs(vy.dotProduct(_Pt0 - ptOp[2]));
		double dOrg_3 = abs(vy.dotProduct(_Pt0 - ptOp[3]));
		double dOpArea = (dH0_3 + dH1_2)/2 * dOpW;
		
		//rectangular
		if (dOpH == dH0_3 && dOpH == dH1_2)
		{
			nType = 0;	
			if (nSwap == 1)
			{
				//ptOp.swap(1,2);//ptOp.swap(1,3);	//ptOp.swap(2,3);;//ptOp.swap(0,1);	ptOp.swap(2,1);	ptOp.swap(2,3);	_Pt0 = ptOp[0];
				}
			else 
				;//{ptOp.swap(1,3); ptOp.swap(2,0);}
			_Pt0 = ptOp[0];
		}
		
		//oval,halfround
		else if (dOpH != dH0_3 && dOpH != dH1_2 && dH0_3 == dH1_2)// //&& dH0_3 == dH1_2// added 23.04.2007 th
			//halfround
			if (dOrg_0 == 0 && dOrg_1 == 0)
				nType = 2;
			//oval 		
			else if (dOrg_0 != 0 && dOrg_1 != 0)
				nType = 1;	
			else
				nType = 5;	
				
		//trapezoid, quarterround		
		else if (dOpH != dH0_3 || dOpH != dH1_2)
			//trapezoid	
			if (dOpArea < plOp.area() + U(10) && dOpArea > plOp.area() - U(10))
				nType = 13;				
			//quarterround			 		
			else
				nType = 3;
			
			if (nSwap == 1){ptOp.swap(0,1);	ptOp.swap(2,1);	ptOp.swap(2,3);	_Pt0 = ptOp[0];}
			else ptOp.swap(3,1);
			_Pt0 = ptOp[0];
						
	}
	
	//+++gothic, pentagon+++
	else if (nNumPtOp == 5){
		double dH0_4 = abs(vy.dotProduct(ptOp[4] - ptOp[0]));
		double dH1_2 = abs(vy.dotProduct(ptOp[2] - ptOp[1]));
		double dH0_3 = abs(vy.dotProduct(ptOp[3] - ptOp[0]));
		double dOpArea = (dH0_4 + dH1_2)/2 * dOpW + (dOpW * (dH0_3 - dH0_4))/2;
		double dOpArea0 =plOp.area();
		// +++pentagon+++
		if (dOpArea <= plOp.area() + U(1) && dOpArea >= plOp.area() - U(1))	
		{
			nType = 9;
			if (nSwap == 1)
			{
				ptOp.swap(0,1);	ptOp.swap(2,1);	ptOp.swap(2,3);		ptOp.swap(3,4);_Pt0 = ptOp[0];				
			}
			if (nSwap == -1)
			{
				ptOp.swap(1,4);	ptOp.swap(2,3);	_Pt0 = ptOp[0];				
			}
		}
		//+++ gothic+++
		else
			nType = 6;						
	}	
	
	
// loop zones
	for (int i = 0; i < 11; i++)
	{
		int nZn = i-5;
		if (bDoZn[i])
		{
			Point3d pt[0];
			Line ln[0];
			Plane pn[0];
			
			//declare offsets of zone 
			double dOff[ptOp.length()];
			int nBotIndex[0], nTopIndex[0];// used points for corner mills
			if (nType == 0 || nType == 13)// rectangular, trapezoid
			{
				if (dOff.length() > 0) nBotIndex.append(0);
				if (dOff.length() > 1) nBotIndex.append(3);
				if (dOff.length() > 2) nTopIndex.append(1);
				if (dOff.length() > 3) nTopIndex.append(2);
				
				if (dOff.length() > 0) dOff[0] = dRAll[i];
				if (dOff.length() > 1) dOff[1] = dTAll[i];
				if (dOff.length() > 2) dOff[2] = dLAll[i];
				if (dOff.length() > 3) dOff[3] = dBAll[i];									
			}
			else if (nType == 3)// quarter
			{
				if (bIsLeft)
				{
					nBotIndex.append(2);
				}
				else
				{
					nBotIndex.append(0);											
				}
								
			}
			else if (nType == 7 || nType == 8)// triangles
			{
				nBotIndex.append(0);
				nBotIndex.append(2);	
				nTopIndex.append(1);	
				if (bIsLeft && nType == 8)
					dOff[0] = dLAll[i];
				else if(!bIsLeft && nType == 8)
					dOff[0] = dRAll[i];
				else //Type 7 iso triangle
					dOff[0] = dTAll[i];	
				dOff[1] = dTAll[i];
				dOff[2] = dBAll[i];											
			}
			else if (nType == 9)// pentagon
			{
				nBotIndex.append(0);
				nBotIndex.append(4);	
				nTopIndex.append(1);
				nTopIndex.append(2);
				nTopIndex.append(3);									
				dOff[0] = dRAll[i];
				dOff[1] = dTAll[i];
				dOff[2] = dTAll[i];
				dOff[3] = dLAll[i];
				dOff[4] = dBAll[i];									
			}			
			
			PLine pl(vz);
			if (nType != 1)// not round
			{
				// collect offset lines
				for (int p = 0; p < ptOp.length(); p++)
				{
					int n = p +1;
					if (n == ptOp.length()) n=0;
					Vector3d vxN = ptOp[n] - ptOp[p];
					vxN.normalize();
					vxN.vis((ptOp[n] + ptOp[p])/2,p);
					Vector3d vyN = vz.crossProduct(vxN);
					vyN.vis((ptOp[n] + ptOp[p])/2,p);
					ln.append(Line(ptOp[p] - vyN * dOff[p], vxN));
					pn.append(Plane(ptOp[p] - vyN * dOff[p], vyN));
				}
				
				// collect offset points
				PLine plQuartMill(vz);
				for (int p = 0; p < ptOp.length(); p++)
				{
					int n = p - 1;
					if (n == -1) n = ptOp.length()-1;					
					pt.append(ln[n].intersect(pn[p],0));
					
					//transform for quarter
					if (nType == 3)
					{
						double dQuarterOff = dLAll[i];	
						if (dBAll[i] != 0)
							dBAll[i] = dQuarterOff ;

						if (bIsLeft)
						{							
							if (p==0) pt[p].transformBy(vx * dQuarterOff  - vy * dBAll[i]);	
							else if (p==1) pt[p].transformBy(-vx * dQuarterOff  + vy * dQuarterOff );		
							else if (p==2) pt[p].transformBy(-vx * dQuarterOff  - vy * dBAll[i]);	
						}
						else
						{							
							if (p==0) pt[p].transformBy(vx * dQuarterOff  - vy * dBAll[i]);	
							else if (p==1) pt[p].transformBy(vx * dQuarterOff  + vy * dQuarterOff );		
							else if (p==2) pt[p].transformBy(-vx * dQuarterOff  - vy * dBAll[i]);	
						}																		
					}
					
					
					if (bIsLeft)
					{
						if (nType == 3 && p == 0)
							plQuartMill.addVertex(pt[0] - vx * U(100));
						// non isoside quarter	
						if (nType == 3 && p == 2 && ptOp.length() > 3)
						{
							pl.addVertex(pt[pt.length()-1],tan(22.5));
							plQuartMill.addVertex(pt[1]);
							plQuartMill.addVertex(pt[2],tan(22.5));
							plQuartMill.addVertex(pt[2] - vy * U(100));	
						}
						// isoside quarter	
						else if (nType == 3 && p == 1 && ptOp.length() < 4)
						{	
							pl.addVertex(pt[pt.length()-1],tan(22.5));	
							plQuartMill.addVertex(pt[0]);
							plQuartMill.addVertex(pt[1],tan(22.5));
							plQuartMill.addVertex(pt[1] - vy * U(100));	
						}							
						//not quarter orstaigth segment																	
						else
							pl.addVertex(pt[pt.length()-1]);								
					}
					else
					{
						if (nType == 3 && pt.length() > 1)
							plQuartMill.addVertex(pt[1] - vy * U(100));						
						// non isoside quarter	
						if (nType == 3 && p == 2 && ptOp.length() > 3)
						{
							pl.addVertex(pt[pt.length()-1],tan(22.5));
							plQuartMill.addVertex(pt[1]);
							plQuartMill.addVertex(pt[2],tan(22.5));	
							plQuartMill.addVertex(pt[2] - vy * U(100));							
						}
						// isoside quarter	
						else if (nType == 3 && p == 2 && ptOp.length() < 4)	
						{
							pl.addVertex(pt[pt.length()-1],tan(22.5));	
							plQuartMill.addVertex(pt[1]);
							plQuartMill.addVertex(pt[2],tan(22.5));	
							plQuartMill.addVertex(pt[2] - vy * U(100));
						}
						//not quarter orstaigth segment																	
						else
							pl.addVertex(pt[pt.length()-1]);		
					}
					
					
					
				}	
				if (nType == 3)
				{
					ElemMill elQuartMill(nZn, plQuartMill, dDepthZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kNoOverShoot );
					el.addTool(elQuartMill);
				}
				double dCornerMillLength = U(100);
				// do corner mill bot
				if (bDoCornerBot[i])
				{
					for (int p = 0; p < nBotIndex.length(); p++)	//
					{
						int m = nBotIndex[p];
						int n = m - 1;
						if (n == -1) n = pt.length()-1;
						Vector3d vxN = pt[m] - pt[n];
						vxN.normalize();
						PLine plMill(vz);
						if (((nBottomTool == 1 || nBottomTool == 2) && p == 0) || p == 1)
							plMill.addVertex(pt[m] - vxN * dCornerMillLength );	
						plMill.addVertex(pt[m]);	
						
						n = m + 1;
						if (n == pt.length()) n = 0;
						vxN = pt[n] - pt[m];
						vxN.normalize();
						if (((nBottomTool == 1 || nBottomTool == 2) && p == 1) || p == 0)					
							plMill.addVertex(pt[m] + vxN * dCornerMillLength );		
						
						ElemMill elMill(nZn, plMill, dDepthBotZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kNoOverShoot );	
						el.addTool(elMill);								
					}// next p			
				}// end if bDoCornerBot
	
	
				// do corner mill top
				if (bDoCornerTop[i])
				{
					for (int p = 0; p < nTopIndex.length(); p++)	
					{
						int m = nTopIndex[p];
						int n = m - 1;
						if (n == -1) n = pt.length()-1;
						Vector3d vxN = pt[m] - pt[n];
						vxN.normalize();
						PLine plMill(vz);
						plMill.addVertex(pt[m] - vxN * dCornerMillLength );	
						plMill.addVertex(pt[m]);	
						
						n = m + 1;
						if (n == pt.length()) n = 0;
						vxN = pt[n] - pt[m];
						vxN.normalize();
						plMill.addVertex(pt[m] + vxN * dCornerMillLength );		
						
						ElemMill elMill(nZn, plMill, dDepthTopZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kNoOverShoot );	
						el.addTool(elMill);								
					}// next p			
				}// end if bDoCornerBot					


				PLine plQuarter[0];
				// include bottom tool
				if ((nBottomTool == 0 || nBottomTool == 2))
				{	
					pl.close();
					plQuarter.append(PLine(vz));	
					
					if (ptOp.length() > 3)		
					{	
						plQuarter[plQuarter.length()-1].addVertex(pt[2]);
						plQuarter[plQuarter.length()-1].addVertex(pt[3]);
						plQuarter[plQuarter.length()-1].addVertex(pt[0]);				
						plQuarter[plQuarter.length()-1].addVertex(pt[1]);	
					}
					else
					{
						if (bIsLeft)
						{
							plQuarter[plQuarter.length()-1].addVertex(pt[1]);
							plQuarter[plQuarter.length()-1].addVertex(pt[2]);
							plQuarter[plQuarter.length()-1].addVertex(pt[0]);		
						}
						else	
						{
							plQuarter[plQuarter.length()-1].addVertex(pt[2]);
							plQuarter[plQuarter.length()-1].addVertex(pt[0]);
							plQuarter[plQuarter.length()-1].addVertex(pt[1]);		
						}										
					}
				}
				else
				{	
					plQuarter.append(PLine(vz));
					if (bIsLeft)
					{
						if (ptOp.length() > 3)
						{
							plQuarter[plQuarter.length()-1].addVertex(pt[0]);		
							plQuarter[plQuarter.length()-1].addVertex(pt[1]);	
						}
						else
						{
							plQuarter[plQuarter.length()-1].addVertex(pt[1]);		
							plQuarter[plQuarter.length()-1].addVertex(pt[2]);	
						}					
					}
					else
					{
						plQuarter[plQuarter.length()-1].addVertex(pt[0]);		
						plQuarter[plQuarter.length()-1].addVertex(pt[1]);	
					}				
			
					//the quarter is not isosided
					if (ptOp.length() > 3)
					{
						plQuarter.append(PLine(vz));
						plQuarter[plQuarter.length()-1].addVertex(pt[2]);		
						plQuarter[plQuarter.length()-1].addVertex(pt[3]);
					}	

					
					
				}				
				
				
			//Saw
				ElemSaw elSaw;pl.vis(3);
				if (nType != 3)
				{
					if (nZn == 2)
						elSaw = ElemSaw(nZn, pl, dDepthZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kNoOverShoot );					
					else
						elSaw = ElemSaw(nZn, pl, dDepthZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kOverShoot );
					el.addTool(elSaw);
				}					
				else
					for (int q = 0; q < plQuarter.length(); q++)
					{
					if (nZn == 2)
						elSaw = ElemSaw(nZn, plQuarter[q], dDepthZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kNoOverShoot );	
					else
						elSaw = ElemSaw(nZn, plQuarter[q], dDepthZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kOverShoot );						
					el.addTool(elSaw);
					}
							
			}
		// end not round
			
		// round
			else
			{
				PlaneProfile ppOp(plOp);
				ppOp.shrink(-dLAll[i]);
				PLine plPP[] = ppOp.allRings();
				if (plPP.length() > 0)
					pl = plPP[0];
				pl.convertToLineApprox(dOpW);			
				ElemMill elMill(nZn, pl, dDepthZn[nZn+5], 1, _kLeft, _kTurnAgainstCourse, _kOverShoot );	
				el.addTool(elMill);		
			}// end round
			
			pl.vis(i);
			
		//noNail
			PLine plNN = pl;
			plNN.convertToLineApprox(dOpW);	
			plNN.close();
			plNN.vis(1);
			ElemNoNail elNN(nZn, plNN);
			el.addTool(elNN);

		}//end if bDoZn	
	}// next i

	
	
	
	
		
//Display

	Display dpModel(nColor);
	dpModel.dimStyle(sDimStyle);
	//display in debug mode
	if (_bOnDebug){
		
		String sTxt = "Left:" + bIsLeft;
		if (nType > -1)
			sTxt = sTxt + " " + sType[nType];
		dpModel.draw(sTxt, _Pt0, vx, vy, 1,0,_kDeviceX);	
	}
	
	for(int i = 0; i < nNumPtOp; i++)
		ptOp[i].vis(i);				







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
M"`#M`-4#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0!#/*$BRIY;I0)L2VEW)
MACRO\J`3)@00".AH&+0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`074FU-HZM_*@ELJ88@<'`H)`!NP/X4`6;23(*'MTH*BRS04-+
MJ#@GF@!00PR.E`"T`%`!0`4`%`!0`4`%`#2Z@X)YH`4$$9'2@!:`"@`H`*`"
M@`H`*`"@`H`*`*EXQWA>W6@F1,H+6P`ZE<4#Z"P*4B"MUH!$%J'&67!'0@F@
M2)U=G&54=!U/_P!:@=PC.XL<8Z4`A$W@8"C@GJ:`%$F>%4D]QZ4!<`[<\*<=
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
@!"N?QH$-P/SI@%``>F*`'1MT4@%2<$&@!Y&&(S0`_]GH
`






#End
