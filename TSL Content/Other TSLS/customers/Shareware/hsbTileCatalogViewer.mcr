#Version 7
#BeginDescription
Version 1.1   03.08.2007   th@hsbCAD.de
DE - zeichnet Produkttabelle des Ziegelkatalogs
      - erfordert <hsbCompany>\abbund\hsbTileCatalog.xml
EN - draws product table of tile catalog
      - requires <hsbCompany>\abbund\hsbTileCatalog.xml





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
// ########################################################################
// Script			:  hsbTileCatalogViewer
// Description	:  draws product table of tile catalog
// Author			:  th@hsbCAD.de	
// Date			: 	03.08.2007
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes		:	
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 31.08.07	th@hsbCAD.de	header description of area tiles corrected
//
// #########################################################################


// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	String sPath = _kPathHsbCompany+ "\\Abbund\\hsbTileCatalog.xml";	
	String sArAreaType[] = { T("|Area|"), T("|Ridge / Hip|")};		
	_Map.readFromXmlFile(sPath);
	
	String sArProducts[0];
	Point3d ptMapIndex[0];
	Map mapX = _Map;
	for (int m = 0; m < mapX.length(); m++)
	{
		if (mapX.hasMap(m))
		{
			Map mapXType = mapX.getMap(m);
			if (mapXType.hasMap("Area"))
			{
				int n = mapXType.indexAt("Area");
				mapXType = mapXType.getMap("Area");	
				for (int o = 0; o < mapXType.length();o++)	
					if(mapXType.hasMap(o))	
					{	
						sArProducts.append(mapX.keyAt(m) + " " + mapXType.keyAt(o));
						ptMapIndex.append(Point3d(m,n,o))	;
					}
			}
		}				
	}
	PropString sProduct(0,sArProducts,T("Product"));
	PropString sDimStyle(1,_DimStyles,T("Dimstyle"));
	PropInt nColor(1,252,T("|Color|"));		
	

		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		_Pt0 = getPoint();
		return;	
	}	
//end on insert________________________________________________________________________________
		_Map.readFromXmlFile(sPath);


// product index
	int nProduct = sArProducts.find(sProduct);
	
		
// START schedule data_______________________________________________________________________START schedule data
	Point3d ptSched[0];
		// matrix to define location in schedule table
		// x = row
		// y = column
		// z = index of array
	Point3d ptFlag[0];
		// matrix to define extended flags for schedule table
		// array has always same length as ptSched
		// x = color
		// y = do scaling
		// z = draw horizontal pline -1 = before, 0 = not , 1 = after
		
	String s0[0], s1[0], s2[0], s3[0], s4[0], s5[0], s6[0], s7[0], s8[0];// data
	int nAlign[] = {_kLeft,_kRight,_kLeft,_kLeft,_kRight,_kRight,_kRight,_kRight,_kCenter};// alignment	
	double dAllW[nAlign.length()];// width	

	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	double dTxtH = dp.textHeightForStyle("O", sDimStyle);	
	double dTxtW = dp.textLengthForStyle("OO", sDimStyle);
	double dLineFeed = 2;	

	int nRowCnt;
		
	// assign header data________________________
	s0.append(T("|Kind|"));		ptSched.append(Point3d(0,0,s0.length()-1)); 	ptFlag.append(Point3d(nColor,0,1));
	s1.append(T("|Index|"));					ptSched.append(Point3d(0,1,s1.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
	s2.append(T("|Description|"));				ptSched.append(Point3d(0,2,s2.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
	s3.append(T("|Article #|"));			ptSched.append(Point3d(0,3,s3.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
	s4.append(T("|min L|"));			ptSched.append(Point3d(0,4,s4.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
	s5.append(T("|max L|"));			ptSched.append(Point3d(0,5,s5.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
	s6.append(T("|min W|"));			ptSched.append(Point3d(0,6,s6.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
	s7.append(T("|max W|"));			ptSched.append(Point3d(0,7,s7.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
	s8.append(T("|Color|"));			ptSched.append(Point3d(0,8,s8.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));

	// assign data
	nRowCnt++;
	
	int m = ptMapIndex[nProduct].X();
	int n = ptMapIndex[nProduct].Y();
	int o = ptMapIndex[nProduct].Z();	
	Map mapN = _Map.getMap(m);
	Map mapO = mapN.getMap(n);
	Map mapP = mapO.getMap(o);

	s0.append(sArAreaType[0]);			ptSched.append(Point3d(nRowCnt,0,s0.length()-1)); 	ptFlag.append(Point3d(nColor,0,-1));
	
	for (int i = 0; i < mapP.length(); i++)	
	{
		if (i>0) nRowCnt++;
		s1.append(mapP.keyAt(i));				ptSched.append(Point3d(nRowCnt,1,s1.length()-1)); 	ptFlag.append(Point3d(20,0,0));
		Map mapTile = mapP.getMap(i);
		s2.append(mapTile.getString("art1"));	ptSched.append(Point3d(nRowCnt,2,s2.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
		s3.append(mapTile.getString("art2"));	ptSched.append(Point3d(nRowCnt,3,s3.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
		s4.append(mapTile.getDouble("LMin"));	ptSched.append(Point3d(nRowCnt,4,s4.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
		s5.append(mapTile.getDouble("LMax"));	ptSched.append(Point3d(nRowCnt,5,s5.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
		s6.append(mapTile.getDouble("WMin"));	ptSched.append(Point3d(nRowCnt,6,s6.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
		s7.append(mapTile.getDouble("WMax"));	ptSched.append(Point3d(nRowCnt,7,s7.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
		s8.append(mapTile.getString("TileColor"));	ptSched.append(Point3d(nRowCnt,8,s8.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));		
	}
	
	if (mapN.hasMap("RidgeHip"))
	{	
		nRowCnt++;
		Map mapOHip= mapN.getMap("RidgeHip");
		if (mapOHip.hasMap(mapO.keyAt(o)))	
		{
			Map mapPHip = mapOHip.getMap(mapO.keyAt(o));	
			s0.append(sArAreaType[1]);	ptSched.append(Point3d(nRowCnt,0,s0.length()-1)); 	ptFlag.append(Point3d(nColor,0,-1));

			for (int i = 0; i < mapPHip.length(); i++)	
			{
				if (i>0) nRowCnt++;
				s1.append(mapPHip.keyAt(i));				ptSched.append(Point3d(nRowCnt,1,s1.length()-1)); 	ptFlag.append(Point3d(20,0,0));
				Map mapTile = mapPHip.getMap(i);
				s2.append(mapTile.getString("art1"));	ptSched.append(Point3d(nRowCnt,2,s2.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
				s3.append(mapTile.getString("art2"));	ptSched.append(Point3d(nRowCnt,3,s3.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
				s4.append(mapTile.getDouble("LMin"));	ptSched.append(Point3d(nRowCnt,4,s4.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
				s5.append(mapTile.getDouble("LMax"));	ptSched.append(Point3d(nRowCnt,5,s5.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
				s6.append(mapTile.getDouble("WMin"));	ptSched.append(Point3d(nRowCnt,6,s6.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
				s7.append(mapTile.getDouble("WMax"));	ptSched.append(Point3d(nRowCnt,7,s7.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
				s8.append(mapTile.getString("TileColor"));	ptSched.append(Point3d(nRowCnt,8,s8.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));		

				// hardware map
				if (mapTile.hasMap("Hardware"))
				{
					Map mapHardWare = mapTile.getMap("Hardware");
					for (int h = 0; h < mapHardWare.length(); h++)
					{
						Map mapHW = mapHardWare.getMap(h);
						nRowCnt++;
						for (int w = 0; w < mapHW.length(); w++)
						{
							
							//s1.append(mapHW.keyAt(w));				ptSched.append(Point3d(nRowCnt,1,s1.length()-1)); 	ptFlag.append(Point3d(20,0,0));
//							Map mapTile = mapP.getMap(i);
							s2.append(mapHW.getString("art1"));	ptSched.append(Point3d(nRowCnt,2,s2.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
							s3.append(mapHW.getString("art2"));	ptSched.append(Point3d(nRowCnt,3,s3.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
							s4.append(mapHW.getInt("AddPerLine"));	ptSched.append(Point3d(nRowCnt,4,s4.length()-1)); 	ptFlag.append(Point3d(nColor,0,0));
						}// next w
					}
				}

			}			
		}
	}

	
	// width col 0
	for (int i = 0; i < s0.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s0[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[0]) dAllW[0] = dTmp;	
	}	
	// width col 1
	for (int i = 0; i < s1.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s1[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[1]) dAllW[1] = dTmp;	
	}
	// width col 2
	for (int i = 0; i < s2.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s2[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[2]) dAllW[2] = dTmp;		}
	// width col 3
	for (int i = 0; i < s3.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s3[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[3]) dAllW[3] = dTmp;	
	}	
	// width col 4
	for (int i = 0; i < s4.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s4[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[4]) dAllW[4] = dTmp;		}	
	// width col 5
	for (int i = 0; i < s5.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s5[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[5]) dAllW[5] = dTmp;	
	}	
	// width col 6
	for (int i = 0; i < s6.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s6[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[6]) dAllW[6] = dTmp;	
	}	
	// width col 7
	for (int i = 0; i < s7.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s7[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[7]) dAllW[7] = dTmp;	
	}	
	// width col 8
	for (int i = 0; i < s8.length(); i++)	{
		double dTmp = dp.textLengthForStyle(s8[i], sDimStyle) + dTxtW;
		if (dTmp > dAllW[8]) dAllW[8] = dTmp;	
	}	
					

// collect column offset	
	double dAllOff[dAllW.length()];
	for (int i = 1; i < dAllW.length();i++)
		dAllOff[i] += dAllOff[i-1]+dAllW[i-1];
	double dSchedWidth = dAllOff[dAllOff.length()-1] + dAllW[dAllW.length()-1];
	
// draw schedule data
	String sTxt[0];
	
	dp.draw(sProduct,_Pt0 + _YW  * dLineFeed  * dTxtH, _XW,_YW, 1, -1);
	
	for (int p = 0; p < ptSched.length();p++)
	{
		int nMyColor = ptFlag[p].X();
		dp.color(nMyColor);
		int x,y,z;
		x = ptSched[p].X();
		y = ptSched[p].Y();
		z = ptSched[p].Z();				

		if (y==0)	sTxt = s0;
		else if (y==1)	sTxt = s1;
		else if (y==2)	sTxt = s2;
		else if (y==3)	sTxt = s3;
		else if (y==4)	sTxt = s4;	
		else if (y==5)	sTxt = s5;
		else if (y==6)	sTxt = s6;
		else if (y==7)	sTxt = s7;
		else if (y==8)	sTxt = s8;			
		if(z< sTxt.length())
		{
			// get location in schedule table
			Point3d ptTxt;
			if (x==0)
			{
				ptTxt = _Pt0 - _YW * x * dLineFeed  * dTxtH + _XW * (0.5 * dAllW[y] +dAllOff[y]);
				dp.draw(sTxt[z], ptTxt, _XW,_YW,_kCenter,-1);
			}
			else
			{
				ptTxt = _Pt0 - _YW * x * dLineFeed  * dTxtH + _XW * ((nAlign[y]+1) * 0.5 * dAllW[y] + dAllOff[y]);
				dp.draw(sTxt[z], ptTxt - _XW * nAlign[y] * 0.5 * dTxtW , _XW,_YW,-nAlign[y],-1);			
			}
						
		// draw horizontal pline if flagged in ptFlag[].Z()	
			int nDrawHorPLine = ptFlag[p].Z();
			if(abs(nDrawHorPLine) == 1)
			{
				Point3d ptHor = ptTxt - _XW * _XW.dotProduct(ptTxt-_Pt0)+ _YW * 0.5 * dTxtH * (dLineFeed - 0.99); 
				if (nDrawHorPLine==1)
					ptHor = ptTxt - _XW * _XW.dotProduct(ptTxt-_Pt0) - _YW * dTxtH * (1+(dLineFeed -0.99)/2); 
				ptHor.vis(nDrawHorPLine);	
				PLine plHor(ptHor , ptHor + _XW * dSchedWidth);
				dp.draw(plHor);			
			}
		}
	}//next p	
				






#End
#BeginThumbnail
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
D4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!__9
`




#End
