#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	double dEps = U(.1);
	
// the key for the posnum and qty subMapX entry
	String sMapKey="hsbMetalPosNum";
	String sArHAlign[] = {T("|Left|"),T("|Center|"),T("|Right|")};
	String sArVAlign[] = {T("|Bottom|"),T("|Center|"),T("|Top|")};
	String sArDisplayMode[] = {T("|View Description|"), T("|View Section|")};		
	String sArHatchPatterns[0];
	sArHatchPatterns.append(T("|None|"));
	sArHatchPatterns.append(_HatchPatterns);
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		// selection set		
		PrEntity ssE(T("|Select Entities|") + " " + T("|(Solids or shopdraw view)|"), Entity());
		Entity ents[0];
  		if (ssE.go())
    		ents = ssE.set();

	// collect sset
		Entity entArSolids[0], entArViews[0];
		for (int i = 0; i < ents.length(); i++)
		{
			if (ents[i].realBody().volume() > pow(dEps,3)) 
			{
				//if(ents[i].bIsKindOf(GenBeam()))
				//	_GenBeam.append((GenBeam)ents[i]);
				entArSolids.append(ents[i]);
			}	
			else if (ents[i].bIsKindOf(ShopDrawView()))
				entArViews.append(ents[i]);
		}	
		
	// toggle mode
		int nMode;
		if (entArViews.length()>0)
		{
			setOPMKey("ViewPort");
			PropString sDisplayMode(3, sArDisplayMode, T("|View Mode|"));
			sDisplayMode.setDescription(T("|This TSL shows the index of a detected view as description or shows the section line at the entity in the selected view.|"));	

			PropString sHAlign(1,sArHAlign,T("|Horizontal|"),1);
			PropString sVAlign(2,sArVAlign,T("|Vertical|"),1);
			PropDouble dTxtH(1,U(40),T("|Text Height|"));	
	
			PropString sDimStyle(0,_DimStyles,T("Dimstyle"));		
			PropInt nColor (0,145,T("Color"));


			showDialog();			
			int nDisplayMode=sArDisplayMode.find(sDisplayMode);
			_Map.setInt("mode", nDisplayMode+1);
			_Entity.append(entArViews);
			_Pt0 = getPoint();
		}	
		else
		{
			PropString sViewNr(1, "A", T("|View Number|"));	
			PropDouble dScale(0,1,T("|Scale of Symbol|"));	
			PropString sLineType(2, _LineTypes, T("|Hatch Pattern|"));	

			PropString sHatchX(3, sArHatchPatterns, T("|Hatch Pattern|") + " " + T("|Front Face|"));
			PropDouble dAngleX(1,1,"   " + T("|Angle|"));		
			PropDouble dScaleX(2,1,"   " + T("|Scale|"));
			
			PropString sHatchZ(4, sArHatchPatterns, T("|Hatch Pattern|")+ " " + T("|Side Face|"));		
			PropDouble dAngleZ(3,1,"   " + T("|Angle|") +" ");		
			PropDouble dScaleZ(4,1,"   " + T("|Scale|")+" " );
			
			PropString sHatchU(5,sArHatchPatterns, T("|Hatch Pattern|")+ " " + T("|unaligned|"));								
			PropDouble dAngleU(5,1,"   " + T("|Angle|") +"  ");		
			PropDouble dScaleU(6,1,"   " + T("|Scale|")+"  " );
			
			showDialog();
			
			_Entity.append(entArSolids);
		// get section line
			_PtG.append(getPoint(T("|Select first point of section line|")));
			Point3d ptLast = _PtG[0];
			while (_PtG.length() < 2) 
			{
				PrPoint ssP2("\n" + T("|Select second point of section line|"),ptLast);
				if (ssP2.go()==_kOk) { // do the actual query
			      ptLast = ssP2.value(); // retrieve the selected point
			      _PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
					// relocate _Pt0 
					_Pt0 = (_PtG[0]+_PtG[1])/2;
			  	}
		  		else  // no proper selection
		     		break; // out of infinite while
			}
			
			PrPoint ssP("\n" + T("|Select direction|"),_PtG[_PtG.length()-1]);
			if (ssP.go()==_kOk)
			      _PtG.append(ssP.value()); 
		}
		return;
	}


// collect sset
	Entity entArViews[0];
	for (int i = 0; i < _Entity.length(); i++)
	{
		Entity ent = _Entity[i];
		if (_Entity[i].bIsKindOf(ShopDrawView()))
			entArViews.append(_Entity[i]);

		else if (ent.bIsKindOf(Beam()))
			_Beam.append((Beam)ent);
	}	
	
// detect mode
	int nMode=_Map.getInt("mode");

// section mode
	if (nMode==0)
	{
		PropString sViewNr(1, "A", T("|View Number|"));	
		PropDouble dScale(0,1,T("|Scale of Symbol|"));	
		
		PropString sDimStyle(0,_DimStyles,T("Dimstyle"));		
		PropString sLineType(2, _LineTypes, T("|Linetype|"));	


			PropString sHatchX(3, sArHatchPatterns, T("|Hatch Pattern|") + " " + T("|Front Face|"));
			PropDouble dAngleX(1,1,"   " + T("|Angle|"));		
			PropDouble dScaleX(2,1,"   " + T("|Scale|"));
			
			PropString sHatchZ(4, sArHatchPatterns, T("|Hatch Pattern|")+ " " + T("|Side Face|"));		
			PropDouble dAngleZ(3,1,"   " + T("|Angle|") +" ");		
			PropDouble dScaleZ(4,1,"   " + T("|Scale|")+" " );
			
			PropString sHatchU(5,sArHatchPatterns, T("|Hatch Pattern|")+ " " + T("|unaligned|"));								
			PropDouble dAngleU(5,1,"   " + T("|Angle|") +"  ");		
			PropDouble dScaleU(6,1,"   " + T("|Scale|")+"  " );
			
			
		PropInt nColor (0,145,T("Color"));
		
	// validate
		if (_PtG.length()<2)
		{
			eraseInstance();
			return;	
		}

	// hatches
		Hatch hatchX(sHatchX, dScaleX); 
		hatchX.setAngle(dAngleX);
		int nHatchX = sArHatchPatterns.find(sHatchX);
		Hatch hatchZ(sHatchZ, dScaleZ); 
		hatchZ.setAngle(dAngleZ);
		int nHatchZ = sArHatchPatterns.find(sHatchZ);
		Hatch hatchU(sHatchU, dScaleU); 
		hatchU.setAngle(dAngleU);
		int nHatchU = sArHatchPatterns.find(sHatchU);
		
	
	// get coordSys from grips
		Vector3d vx = _PtG[1]-_PtG[0]; vx.normalize();
		Vector3d vz = _PtG[1]-_PtG[2]; vz.normalize();	
		Vector3d vy	= vx.crossProduct(-vz);vy.normalize();
		vz = vx.crossProduct(vy);
		vx.vis(_Pt0,1);
		vy.vis(_Pt0,3);
		vz.vis(_Pt0,150);
		
	// set the coordSys of the instance to be used in a shopdraw view
		_XE = vx;
		_YE = vy;
		_ZE = vz;
		_Map.setInt("definesShopdrawSection",true);
		
	
	// section depth
		double dX= vx.dotProduct(_PtG[1]-_PtG[0]);	 	
		double dY= U(20000);	 
		double dZ= vz.dotProduct(_Pt0-_PtG[2]);
		if (dZ<dEps) dZ =U(1);
		
	// the section body		 	
		Body bdSectionQuader(_Pt0,vx,vy,vz,dX,dY,dZ,0,0,-1);
		bdSectionQuader.vis(4);
		double dVolumeGros = bdSectionQuader.volume();
		Body bdSection;

	// Display
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
		//dp.draw(scriptName(),_Pt0,vx,vy,1,0);	
		
	// collect the entities to be visualized
		for (int i=0;i<_Entity.length();i++)
		{
			Entity ent = _Entity[i];
			setDependencyOnEntity(ent);
			Body bdArSection[0];
			Body bdThis;
	
		// the section of this entity could be dependent from sliced sub-entities
			Entity ents[0];
			if (ent.bIsKindOf(MassGroup()))
				ents = ((MassGroup)ent).entity();
			else
				ents.append(ent);	
				
		// loop and slice all ents
			for (int j=0;j<ents.length();j++)
			{
				Vector3d vxEnt = vx, vyEnt=vy, vzEnt=vz;
				if (ents[j].bIsKindOf(MassGroup()) || ents[j].bIsKindOf(MassElement()))
				{
					MassGroup m = (MassGroup)ents[j];
					if (m.bIsValid())
					{
						vxEnt = m.coordSys().vecX();
						vyEnt = m.coordSys().vecY();
						vzEnt = m.coordSys().vecZ();	
					}
					else
					{
						MassElement m = (MassElement)ents[j];
						vxEnt = m.coordSys().vecX();
						vyEnt = m.coordSys().vecY();
						vzEnt = m.coordSys().vecZ();									
					}
					
					Map mapPos = ents[j].subMapX(sMapKey);
					int nPos = mapPos.getInt("PosNum");
					int nQty = mapPos.getInt("Qty");						
					if (mapPos.getInt("Qty")<1) continue;
				}
				else if (ents[j].bIsKindOf(GenBeam()))
				{
					GenBeam m = (GenBeam)ents[j];
					vxEnt = m.coordSys().vecX();
					vyEnt = m.coordSys().vecY();
					vzEnt = m.coordSys().vecZ();	
				}
				else if (ents[j].bIsKindOf(TslInst()))
				{
					TslInst m = (TslInst)ents[j];
					vxEnt = m.coordSys().vecX();
					vyEnt = m.coordSys().vecY();
					vzEnt = m.coordSys().vecZ();	
				}
				else if (ents[j].bIsKindOf(Element()))
				{
					Element m = (Element)ents[j];
					vxEnt = m.coordSys().vecX();
					vyEnt = m.coordSys().vecY();
					vzEnt = m.coordSys().vecZ();	
				}				
				else if (ents[j].bIsKindOf(Opening()))
				{
					Opening m = (Opening)ents[j];
					vxEnt = m.coordSys().vecX();
					vyEnt = m.coordSys().vecY();
					vzEnt = m.coordSys().vecZ();	
				}
				
			// get the body	
				bdThis = ents[j].realBody();
				bdThis.intersectWith(bdSectionQuader);
				if (bdThis.volume()>pow(dEps,3))	
				{
					bdArSection.append(bdThis);
				// slice it if any pattern required
					if ((nHatchX+nHatchZ+nHatchU)>0)
					{
						PlaneProfile pp=bdThis.getSlice(Plane(_Pt0,vz));
						//pp.vis(3);
						dp.color(ents[j].color());
						dp.draw(pp);
						if (vxEnt.isParallelTo(vz) && nHatchX>0)
						{
							PlaneProfile ppX(CoordSys(_Pt0,vyEnt,vzEnt,vxEnt));
							ppX.unionWith(pp);
							dp.draw(ppX,hatchX);
						}
						else if ((vyEnt.isPerpendicularTo(vz) || vzEnt.isPerpendicularTo(vz)) && nHatchZ>0)
						{
							PlaneProfile ppZ(CoordSys(_Pt0,vxEnt,vyEnt,vzEnt));
							if (vzEnt.isPerpendicularTo(vz))
								ppZ = PlaneProfile(CoordSys(_Pt0,vxEnt,vzEnt,-vyEnt));	
							ppZ.unionWith(pp);						
							dp.draw(ppZ,hatchZ);
						}
						else if (!vxEnt.isParallelTo(vz) &! vyEnt.isPerpendicularTo(vz) &! vzEnt.isPerpendicularTo(vz) && nHatchU>0)
							dp.draw(pp,hatchU);									
					}
				} 		
			}

			
		// draw the collection of bodies	
			dp.color(nColor);
			for (int j=0;j<bdArSection.length();j++)
			{
				dp.draw(bdArSection[j]);	
			}
		}	
	
	
	// Symbols
		if(1)
		{
			Map mapChild, mapSymbol;
			
			double dTxtL=  dp.textLengthForStyle(sViewNr ,sDimStyle)*2;
			double dW = sqrt(2*pow(dTxtL*1.05,2));
			Point3d pt = _PtG[0]+vz*dW;
			// createposnum mask
			PLine plPosNum(vy);
			plPosNum.createCircle(pt,vy,dTxtL);
	
			PLine plArrow(vy);		
			plArrow.addVertex(pt - vx*dW); 
			plArrow.addVertex(pt - vz*dW); 
			plArrow.addVertex(pt + vx*dW); 
			plArrow.addVertex(pt+vx*(dTxtL));
			plArrow.addVertex(pt-vx*(dTxtL),pt-vz*(dTxtL));				
			plArrow.close();
			
		// first grip
			dp.draw(sViewNr,pt,vx,-vz,0,0);
			dp.draw(plPosNum);		
			dp.draw(PlaneProfile(plArrow),_kDrawFilled);
			
			mapChild= Map();
			mapChild.setString("text", sViewNr);
			mapChild.setPoint3d("ptOrg", pt,_kAbsolute);
			mapChild.setDouble("xFlag", 0);
			mapChild.setDouble("yFlag", 0);
			mapChild.setDouble("textHeight",dp.textHeightForStyle(sViewNr ,sDimStyle));			
			mapChild.setInt("color", nColor);
			mapSymbol.appendMap("childSymbol",mapChild);	
	
			mapChild= Map();
			mapChild.setPLine("pline", plPosNum,_kAbsolute);
			mapChild.setInt("isCircle", true);
			mapChild.setInt("color", nColor);;
			mapSymbol.appendMap("childSymbol",mapChild);
	
			mapChild= Map();
			mapChild.setPLine("pline", plArrow,_kAbsolute);
			//mapChild.setString("hatch", "SOLID");
			//mapChild.setDouble("hatchScale", 1);
			//mapChild.setDouble("hatchAngle", 0);
			mapChild.setInt("color", nColor);;
			mapSymbol.appendMap("childSymbol",mapChild);
	
		// second grip
			Vector3d vxTrans = _PtG[1]-_PtG[0];
			plArrow.transformBy(vxTrans );
			plPosNum.transformBy(vxTrans);
			pt.transformBy(vxTrans);		
			dp.draw(sViewNr,pt,vx,-vz,0,0);
			dp.draw(plPosNum);		
			dp.draw(PlaneProfile(plArrow),_kDrawFilled);
			
			mapChild= Map();
			mapChild.setString("text", sViewNr);
			mapChild.setPoint3d("ptOrg", pt,_kAbsolute);
			mapChild.setDouble("xFlag", 0);
			mapChild.setDouble("yFlag", 0);
			mapChild.setDouble("textHeight",dp.textHeightForStyle(sViewNr ,sDimStyle));		
			mapChild.setInt("color", nColor);
			mapSymbol.appendMap("childSymbol",mapChild);	
	
			
			mapChild= Map();
			mapChild.setPLine("pline", plPosNum,_kAbsolute);
			mapChild.setInt("isCircle", true);
			mapChild.setInt("color", nColor);;
			mapSymbol.appendMap("childSymbol",mapChild);	
			
			mapChild= Map();
			mapChild.setPLine("pline", plArrow,_kAbsolute);
			//mapChild.setString("hatch", "SOLID");
			//mapChild.setDouble("hatchScale", 1);
			//mapChild.setDouble("hatchAngle", 0);
			mapChild.setInt("color", nColor);;
			mapSymbol.appendMap("childSymbol",mapChild);
		
			
	
		// section line
			dp.lineType(sLineType);
			PLine plSection(_PtG[0],_PtG[1]);
			dp.draw(plSection);	
			mapChild= Map();
			mapChild.setPLine("pline", plSection,_kAbsolute);
			mapChild.setString("lineType", sLineType);
			mapChild.setInt("color", nColor);;
			mapSymbol.appendMap("childSymbol",mapChild);
		
		// the coordSys of the symbol
			Map mapCoord;
			mapCoord.setPoint3d("_Pt0",_Pt0,_kAbsolute);
			
			mapCoord.setVector3d("vx",vx);
			mapCoord.setVector3d("vy",vy);
			mapCoord.setVector3d("vz",vz);
			mapCoord.setVector3d("vecView",vy);
			mapSymbol.setMap("coordSys",mapCoord);	
			_Map.setMap("SectionSymbol[]", mapSymbol);
			
				
		}
	}// END IF section mode
	
	
//___________________________________________________________________________________________________________________________
//shopdraw view modes
	else if (nMode==1 || nMode==2)
	{
		setOPMKey("ViewPort");
	// validate
		if (_Entity.length()<1)
		{
			eraseInstance();
			return;			
		}			

	// redclare properties
		PropString sDisplayMode(3, sArDisplayMode, T("|View Mode|"));
		sDisplayMode.setDescription(T("|This TSL shows the index of a detected view as description or shows the section line at the entity in the selected view.|"));	
		sDisplayMode.setReadOnly(true);	
		PropString sHAlign(1,sArHAlign,T("|Horizontal|"),1);
		PropString sVAlign(2,sArVAlign,T("|Vertical|"),1);
		PropDouble dTxtH(1,U(40),T("|Text Height|"));	

		PropString sDimStyle(0,_DimStyles,T("Dimstyle"));		
		PropInt nColor (0,145,T("Color"));
		
	// alignment flags
		double dXFlag = sArHAlign.find(sHAlign)-1;
		double dYFlag = sArVAlign.find(sVAlign)-1;
		
	// the view		
		ShopDrawView sdv;
		for (int i=0; i<_Entity.length(); i++)
		{
			if (_Entity[i].bIsKindOf(ShopDrawView()))
			{
				sdv = (ShopDrawView)_Entity[i];
				break;	
			}
		}
		
		// get view data		
		int bError = 0; // 0 means FALSE = no error
		CoordSys ms2ps, ps2ms;
		if (!bError && !sdv.bIsValid()) bError = 1;
		   
		// interprete the list of ViewData in my _Map
		ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
		int nIndFound = ViewData().findDataForViewport(arViewData, sdv);// find the viewData for my view
		if (!bError && nIndFound<0) bError = 2; // no viewData found
		
		Entity ents[0];
		if (!bError)
		{
			ViewData vwData = arViewData[nIndFound];
			ms2ps = vwData.coordSys(); // transformation to view
		
			// collect the entities of the view
				ents = vwData.showSetDefineEntities();
		}
		ps2ms = ms2ps;
		ps2ms .invert();

	// Display	
		Display dp(nColor);
		dp.dimStyle(sDimStyle);
		dp.textHeight(dTxtH);
		String sTxt = sArDisplayMode[nMode-1];

	// the main defining entity
		if (ents.length()<1)
		{
			dp.draw(sTxt , _Pt0, _XW,_YW, dXFlag,dYFlag);
			return;
		}
		Entity entThis = ents[0];		
	// the defining entity varies by mode. a different search is required for massgroups
		// mode=1 TslInst
		// mode=2 MassGroup
		
	// view index mode		
		if (nMode==1)
		{
			TslInst tsl = (TslInst)entThis ;			
			if (!tsl.bIsValid() || tsl.scriptName() != scriptName()) 
			{
				//dp.draw(sTxt , _Pt0, _XW,_YW, dXFlag,dYFlag);
				return;
			}	
					
		// get data from my model space brother
			sTxt = tsl.propString(1);				
			sTxt = sTxt +"-"+sTxt;				
			dp.draw(sTxt , _Pt0, _XW,_YW, dXFlag,dYFlag);	
		}
	// END view index mode	
	
	//shopdraw view mode section
		else if (nMode==2 && entThis.bIsKindOf(MassGroup()))
		{	
			MassGroup mg= (MassGroup)entThis;
			ents = mg.entity();
			
		// loop all entities to collect a potential section
			for(int e=0;e<ents.length();e++)
			{
				TslInst tsl = (TslInst)ents[e] ;	
				if (!tsl.bIsValid() || tsl.scriptName() != scriptName()) continue;

		// get the collection of plines, hatch etc from map
				Map mapSymbols = tsl.map().getMap("SectionSymbol[]");
				Map mapCoordSys = mapSymbols.getMap("coordSys");
				// build the transformation
				Point3d ptFrom, ptTo;
				ptFrom = mapCoordSys.getPoint3d("_Pt0");
				ptTo = ptFrom;//sdv.coordSys().ptOrg();
				ptTo.transformBy(ms2ps);

				Vector3d vecView=mapCoordSys.getVector3d("vecView");
				vecView.transformBy(ms2ps);
				if (vecView.isPerpendicularTo(_ZW))continue;

				// loop symbols
				for(int s=0;s<mapSymbols.length();s++)
				{			
					Map mapSymbol = mapSymbols.getMap(s);			
					if (mapSymbol.hasPLine("pline") &! (!vecView.isParallelTo(_ZW) && mapSymbol.getInt("isCircle")))
					{					
						// set linetype					
						if (mapSymbol.hasString("lineType"))
							dp.lineType(mapSymbol.getString("lineType"));

						// set color
						int nThisColor =mapSymbol.getInt("color");
						if (nColor==-1) dp.color(nThisColor);

						// the pline
						PLine pl = mapSymbol.getPLine("pline");
						pl.transformBy(ms2ps);	
						dp.draw(pl);
				
						// hatch
						if (mapSymbol.hasString("hatch"))
						{
							Hatch hatch(mapSymbol.getString("hatch"),mapSymbol.getDouble("hatchScale"));
							hatch.setAngle(mapSymbol.getDouble("hatchAngle"));
							dp.draw(PlaneProfile(pl),hatch);	
						}
					}
					else if (mapSymbol.hasString("text"))
					{
						String sTxt = 	mapSymbol.getString("text");
						Point3d pt = mapSymbol.getPoint3d("ptOrg");
						pt.transformBy(ms2ps);
						double dTextHeight = mapSymbol.getDouble("textHeight");
						dp.textHeight(dTextHeight);
						int nThisColor =mapSymbol.getInt("color");
						if (nColor==-1) dp.color(nThisColor);
						dp.draw(sTxt ,pt,_XW,_YW,0,0);
					}					
			
				}// next s
			}// next e entitiy of MassGroup
			
			//dp.draw(scriptName() + sTxt , _Pt0, _XW,_YW, 0,0,_kDeviceX);			
		}	
		else
			dp.draw(sTxt , _Pt0, _XW,_YW, dXFlag,dYFlag);
	// END shopdraw view mode section	
	}// end if shopdraw view mode
	
	

	
	

			

#End
#BeginThumbnail


#End
