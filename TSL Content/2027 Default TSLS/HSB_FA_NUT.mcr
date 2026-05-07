#Version 8
#BeginDescription
#Versions
Version 1.0 28.03.2025 HSB-23776 initial version


This Tsl generates the solid model for the specified type of fastener assembly component and is not intended for insertion into the drawing.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//region <History>
// #Versions
// 1.0 28.03.2025 HSB-23776 initial version , Author Thorsten Huck

/// <insert Lang=en>
/// Pick insertion point for debug display
/// </insert>

// <summary Lang=en>
// This tsl generates the solid model for the specified type of fastener assembly component and is not intended for insertion into the drawing.
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "HSB_FA_NUT")) TSLCONTENT
//endregion


//region Constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	int bDebug=_bOnDebug;
	String category = T("|General|");		
//end Constants//endregion

//region Functions #FU
	
//region Function Hexagon
	// returns a hexagonal pline defined by the innner circle of a given outer radius
	PLine Hexagon(CoordSys cs, double radius)
	{ 
	// Define inner circle hexagon
		PLine plHex;
		double radiusI = radius / (sqrt(3) * .5);
		for (int i = 0; i < 6; i++)
		{
			double angle= i*60+90;
			Point3d pt (radiusI*cos(angle), radiusI*sin(angle),0);
			plHex.addVertex(pt);
		}
		plHex.close();		
		plHex.transformBy(cs);

		return plHex;
	}//endregion

//region Function HexHead
	// returns the body of an hexagonal head
	// int facetMode: 0=do not trim facets, 1=bottom, 2=top, 3=both
	Body HexHead(PLine plHex, double diameter, double diameterOuter, double dH, int facetMode)
	{ 
		if (dH<dEps)
		{ 
			//unexpected
			return Body();
		}
	// Create the hexagonal body
		Body bd(plHex, Point3d(0,0,dH));
		double dRadiusI = .5*diameterOuter / (sqrt(3) * .5);
		
	// Modify to medium details	

	// subtract inner cylinder
		if (diameter>dEps)
			bd.subPart(Body (Point3d(0,0,-dEps), Point3d(0,0,dH+dEps), 0.5*diameter));			//bd.vis(4);		
		
	// subtract tips of hexagon
		{ 
			PLine pl1, pl2;
			pl1.createCircle(_PtW-_ZW*dEps, _ZW, .5*diameterOuter*1.11);	//pl1.vis(2);
			pl2.createCircle(_PtW-_ZW*dEps, _ZW, diameterOuter);
			Body bdCyl(pl2, _ZW * 2*dH, 1);
			bdCyl.subPart(Body(pl1, _ZW * 3*dH, 1));						//bdCyl.vis(1);	
			bd.subPart(bdCyl);				
		}
	
	// subtract facets
		if(facetMode>0)
		{ 
			double dZ = .08 * (diameter>dEps?diameter:.9*diameterOuter);
			
			PLine pl(_YW);
			pl.addVertex(_PtW - _XW * dRadiusI*1.5+_ZW*dZ);
			pl.addVertex(_PtW - _XW * dRadiusI+_ZW*dZ);
			pl.addVertex(_PtW - _XW * dRadiusI*.9);
			pl.addVertex(_PtW - _XW * dRadiusI*.9-_ZW*U(5));
			pl.close();													//pl.vis(3);
			
			PLine plPath; plPath.createCircle(_PtW-_ZW*dEps, _ZW, .45*diameterOuter);
			plPath.vis(162);
			Body cone(pl, plPath,16);									//cone.vis(6);
			if (!cone.isNull())
			{ 
				if (facetMode!=2)
					bd.subPart(cone);
					
				if (facetMode!=1)
				{ 
					CoordSys csMirr; csMirr.setToMirroring(Plane(_PtW + _ZW * .5 * dH, _ZW));
					cone.transformBy(csMirr);							//cone.vis(6);
					bd.subPart(cone);					
				}				
			}		
		}
	
		return bd;
	}//endregion
		
//endregion 

//region Get Data from FastenerAssembly through the _Map
	String sMapPath = "FastenerAssembly\\SimpleComponent\\";
	double dStackThickness = _Map.getDouble(sMapPath +"ComponentData\\dStackThickness");
	double dDiameterOuter= _Map.getDouble(sMapPath +"ComponentData\\dSinkDiameter");
	double dDiameter= _Map.getDouble(sMapPath +"ComponentData\\dMainDiameter");
	String norm= _Map.getString(sMapPath +"ComponentData\\norm");

	String tDisabled = T("<|Disabled|>");
	String sNorms[] = { tDisabled}; // TODO add norms for special displays

// debug
// in case the tsl is not fired from the bOnDrawFastenerComponent it is probably added to the db.
	int bIsResident;
	if (_ThisInst.handle()!="")  // is db resident
	{
	
		String sDiameterName=T("|Diameter|");	
		PropDouble dPDiameter(nDoubleIndex++, U(10), sDiameterName);	
		dPDiameter.setDescription(T("|Defines the Diameter|"));
		dPDiameter.setCategory(category);
		dDiameter= dPDiameter;
	
		String sDiameterOuterName=T("|DiameterOuter|");	
		PropDouble dPDiameterOuter(nDoubleIndex++, U(20), sDiameterOuterName);	
		dPDiameterOuter.setDescription(T("|Defines the outer diameter|"));
		dPDiameterOuter.setCategory(category);
		dDiameterOuter= dPDiameterOuter;	

		String sStackThicknessName=T("|StackThickness|");	
		PropDouble dPStackThickness(nDoubleIndex++, U(0), sStackThicknessName);	
		dPStackThickness.setDescription(T("|Defines the StackThickness|"));
		dPStackThickness.setCategory(category);
		dStackThickness  = dPStackThickness;

		String sNormName=T("|Norm|");	
		PropString sNorm(nStringIndex++, sNorms, sNormName);	
		sNorm.setDescription(T("|Defines the Norm|"));
		sNorm.setCategory(category);
		sNorm.setReadOnly(sNorms.length() < 2?true : false);
		norm = sNorm;

		bIsResident=true;
	}	
//endregion

//reportNotice("\n"+_Map.getMap("FastenerAssembly\\SimpleComponent\\ComponentData"));
	
//region Specify plines and solid
	// entity coordinate system
	CoordSys cs(_Pt0,_XE, _YE,_ZE);

	PLine plHex = Hexagon(CoordSys(), .5*dDiameterOuter);
	Body bd = HexHead(plHex, dDiameter,dDiameterOuter, dStackThickness, 3);// 3 = all facets
	bd.transformBy(cs);

	PLine plSimples[] = { plHex};
	plHex.transformBy(_ZW * dStackThickness);
	plSimples.append(plHex);
	plSimples.append(PLine(_PtW,_PtW+_ZW*dStackThickness));
	PLine plThreads[] = { };		
//endregion 

//region Displays and draw

// Default display
	Display dp(-1);
	dp.draw(bd);
	if (bIsResident)  // is db resident
	{
	// draw solid in side view	
		CoordSys csAlign;
		csAlign.setToAlignCoordSys(_Pt0,_XE, _YE,_ZE, _Pt0-_XE*1.5*dDiameterOuter,-_ZE, _YE,_XE)	;
		bd.transformBy(csAlign);
		dp.draw(bd);

	// draw scriptName
		dp.textHeight(U(20));
		dp.draw(scriptName(),_Pt0 + _XE*dDiameterOuter, _XE,_YE,1,0);
				
	}


// Draw simple linework
	if (plSimples.length()>0)
	{ 
		Display dpS(bIsResident?2:-1);
		dpS.showInDxa(true);
		dpS.showInDispComp(_kSimpleModel);		
		for (int i=0;i<plSimples.length();i++) 
		{ 
			plSimples[i].transformBy(cs);
			dpS.draw(plSimples[i]); 
//			if (bIsResident)
//			{
//				dpS.draw(PlaneProfile(plSimples[i]), _kDrawFilled,60);
//			} 
		}//next i	
	}
//// Draw threads linework
//	if (plThreads.length()>0)
//	{ 
//		Display dpS(bIsResident?6:-1);
//		dpS.showInDxa(true);
//		dpS.showInDispComp(_kThread);		
//		for (int i=0;i<plThreads.length();i++) 
//		{ 
//			plThreads[i].transformBy(cs);
//			dpS.draw(plThreads[i]); 
//			if (bIsResident)
//			{
//				dpS.draw(PlaneProfile(plThreads[i]), _kDrawFilled,60);
//			} 
//		}//next i	
//	}		
//endregion 


#End
#BeginThumbnail

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-23776 initial version" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="3/28/2025 11:44:30 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End