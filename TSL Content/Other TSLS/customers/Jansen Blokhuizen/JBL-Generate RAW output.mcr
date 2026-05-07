#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
07.01.2010  -  version 1.18












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 18
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Generate RAW output for the selected elements
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.18" date="07.01.2010"></version>

/// <history>
/// AS - 1.00 - 03.04.2009 - Pilot version
/// AS - 1.01 - 07.04.2009 - Add projectNumber and Location to settings map
/// AS - 1.02 - 07.04.2009 - Add an eraseInstance at the end. The files are created.
/// AS - 1.03 - 07.04.2009 - Add version to settings map of the output
/// AS - 1.04 - 16.04.2009 - Tool withg toolindex 2 is always positioned at on of the extremes of the beam.
/// AS - 1.05 - 16.04.2009 - hsbGrooveAtSplitLocation is also a tool withindex 2
/// AS - 1.06 - 17.04.2009 - Round to 1 decimal
/// AS - 1.07 - 06.05.2009 - Multiple elements exported in 1 element map.
///							Name is element number + posnum.
/// AS - 1.08 - 18.05.2009 - Also export beams without tools
/// AS - 1.09 - 19.05.2009 - Round to 0 decimals
/// AS - 1.10 - 14.07.2009 - Ignore small openings (H or W < 100 mm)
/// AS - 1.11 - 20.07.2009 - Ignore duplicate tools
/// AS - 1.12 - 21.08.2009 - Toolindex 2 is always at one of the extremes of the beam
/// AS - 1.13 - 08.09.2009 - Name of groove is changed
/// AS - 1.14 - 15.10.2009 - Invalid tool if index == 2 and position is not within 2 mm of one of the ends
/// AS - 1.15 - 19.10.2009 - Report message when tool is outside the beam
/// AS - 1.16 - 26.10.2009 - Fix bug on invalid toolposition at beams next to openings
/// AS - 1.17 - 12.11.2009 - Toolposition of tooling must be within dMillingDepth from one of the ends
/// AS - 1.18 - 07.01.2010 - Use sublabel as name (use in combination with JBL-Numbering)
/// </history>

double dEps = U(.1,"mm");

//Tools
String arSToolType[0];
arSToolType.append("AnalysedDrill");					//toolindex = 0; 1,0,0,0
arSToolType.append("AnalysedLogNotch");				//toolindex = 1; 0,1,1,0
arSToolType.append("JBL-GrooveAtSplitLocation");		//toolindex = 2; 0,0,0,1

double dMillingDepth = U(32);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
//	//Showdialog
//	if (_kExecuteKey=="")
//		showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), ElementLog());
	if (ssE.go())
		_Element.append(ssE.elementSet());
		
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

//Draw scriptname
Display dp(-1);
dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0, _kDevice);

//General map with the RAW data for all the selected elements
Map mapRAW;

//Map with the settings
Map mapSettings;
mapSettings.setInt("OutputMode", 0);//arSOutputMode.find(sOutputMode));
mapSettings.setString("Version", _ThisInst.version());
mapSettings.setString("Location", _kPathDwg);
mapSettings.setString("ProjectNumber", projectNumber());

//Map with the RAW data for this elment
Map mapElement;
for( int e=0;e<_Element.length();e++ ){
	//Get the log
	ElementLog el = (ElementLog)_Element[e];
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	//Plane of element
	Plane pnElZ(csEl.ptOrg(), vzEl);	
	
	//All openings in this element
	PlaneProfile arPpOpening[0];
	Opening arOp[] = el.opening();
	for( int i=0;i<arOp.length();i++ ){
		OpeningLog op = (OpeningLog)arOp[i];
		
		Body bdOp(op.plShape(), vzEl);
		Point3d ptOp = bdOp.ptCen();
		
		double dOpW = op.width();
		double dOpH = op.height();
		
		if( dOpH < U(100) || dOpW < U(100) )
			continue;
		
		double dWidthL = op.dWidthLeft();
		double dWidthR = op.dWidthRight();
		
		Point3d ptBL = ptOp - vxEl * (.5 * dOpW + dWidthL) - vyEl * .5 * dOpH;
		Point3d ptTR = ptOp + vxEl * (.5 * dOpW + dWidthR) + vyEl * .5 * dOpH;
		
		PLine plOp(vzEl);
		plOp.createRectangle(LineSeg(ptBL, ptTR), vxEl, vyEl);
		plOp.vis(i);
		//Add to array with planeProfiles
		PlaneProfile ppOpening(csEl);
		ppOpening.joinRing(plOp, _kAdd);
		arPpOpening.append(ppOpening);
	}
	
	//Get all the beams
	Beam arBm[] = el.beam();
	for( int i =0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
					
		if( _bOnDebug )
			bm.realBody().vis();
		
		//Coordsys
		CoordSys csBm = bm.coordSys();
		Point3d ptBm = csBm.ptOrg();
		Vector3d vxBm = csBm.vecX();
		Vector3d vyBm = csBm.vecY();
		Vector3d vzBm = csBm.vecZ();
		
		// line
		Line lnBmX(ptBm, vxBm);
		
		// extremes
		Point3d arPtBmVertices[] = bm.realBody().allVertices();
		arPtBmVertices = lnBmX.orderPoints(arPtBmVertices);
		if( arPtBmVertices.length() < 2 )
			continue;
		// ptMin & ptMax		
		Point3d ptBmMin = arPtBmVertices[0];//bm.ptRef() + vxBm * bm.dLMin();
		ptBmMin = lnBmX.closestPointTo(ptBmMin);
		ptBmMin.vis(4);
		Point3d ptBmMax = arPtBmVertices[arPtBmVertices.length() - 1];//bm.ptRef() + vxBm * bm.dLMax();
		ptBmMax = lnBmX.closestPointTo(ptBmMax);
		ptBmMax.vis(6);
		
		// sizes
		double dBmL = (ptBmMin - ptBmMax).length();//bm.solidLength();
		double dBmW = bm.solidWidth();
		double dBmH = bm.solidHeight();
		// rounded length
		double dRoundedBeamLength = round(dBmL);
		
		// store extremes
		Point3d arPtBm[] = {ptBmMin, ptBmMax};
		
		// map with the RAW data for this beam
		Map mapBeam;
		
		//Get the tools
		Entity arEntTools[]=bm.eToolsConnected();
		for( int j=0;j<arEntTools.length();j++ ){
			Entity entTool = arEntTools[j];
			TslInst tslTool = (TslInst)entTool;
			
			if( !tslTool.bIsValid() )
				continue;
				
			String sToolType = tslTool.scriptName();
			//reportNotice("\n"+sToolType);

			//Find the Middle point of the tool
			Point3d ptTool = tslTool.ptOrg();
			ptTool = Line(bm.ptCen(), bm.vecX()).closestPointTo(ptTool);
			ptTool = pnElZ.closestPointTo(ptTool);				
						
			//Tool must be on beam, not outside
			if( (vxBm.dotProduct((ptBmMin - vxBm * U(2)) - ptTool) * vxBm.dotProduct((ptBmMax + vxBm * U(2)) - ptTool)) > 0 ){
				ptTool.vis(1);
				continue;
			}
			
	//		ptTool.vis(3);
			
			//Find the tool index
			int nIndexTool = arSToolType.find(sToolType);
			if( nIndexTool == -1 )
				continue;			
			
			//Calculate the position
			double dPosition = vxBm.dotProduct(ptTool - ptBmMin);
			dPosition = round(dPosition);
			
			//Update toolposition if index ==2 and position is not beamlength or 0
			if( nIndexTool == 2 ){
				if( abs(dPosition - dRoundedBeamLength) < U(2) )
					dPosition = dRoundedBeamLength;
				else
					dPosition = 0;
			}
			
			//map with the RAW data for this tool
			Map mapTool;
			mapTool.setInt("ToolIndex", nIndexTool);
			mapTool.setDouble("Position", dPosition);
			mapBeam.appendMap("Tool", mapTool);
		}
		
		AnalysedTool arTools[] = bm.analysedTools();
		for( int j=0;j<arTools.length();j++ ){
			AnalysedTool tool = arTools[j];
			
			//Tooltype
			String sToolType = tool.toolType();
			//reportNotice("\n"+sToolType);
			
			ToolEnt tlEnt = tool.toolEnt();
			//Find the Middle point of the tool
			Point3d ptTool = tlEnt.ptOrg();
			ptTool = Line(bm.ptCen(), bm.vecX()).closestPointTo(ptTool);
			ptTool = pnElZ.closestPointTo(ptTool);				
						
			//Tool must be on beam, not outside
			if( (vxBm.dotProduct((ptBmMin - vxBm * U(2)) - ptTool) * vxBm.dotProduct((ptBmMax + vxBm * U(2)) - ptTool)) > 0 ){
				ptTool.vis(1);
				reportMessage(TN("|Tool is located outside the beam; Tool: |" + sToolType + "on beam: " + bm.label() + bm.posnum()));
				continue;
			}
			
			ptTool.vis(3);
			
			//Find the tool index
			int nIndexTool = arSToolType.find(sToolType);
			if( nIndexTool == -1 )
				continue;			
			
			//Calculate the position
			double dPosition = vxBm.dotProduct(ptTool - ptBmMin);
			dPosition = round(dPosition);
			
			//Update toolposition if index ==2 and position is not beamlength or 0
			if( nIndexTool == 2 ){
				if( abs(dPosition - dRoundedBeamLength) < U(5) )
					dPosition = dRoundedBeamLength;
				else
					dPosition = 0;
			}
			
			//Check if it is a duplicate tool
			int duplicateTool = FALSE;
			for( int k=0;k<mapBeam.length();k++ ){
				if( mapBeam.keyAt(k) != "Tool" )
					continue;
				
				Map tool = mapBeam.getMap(k);
				double position = tool.getDouble("Position");
				int index = tool.getInt("ToolIndex");
				
				if( nIndexTool == index && position == dPosition ){
					duplicateTool = TRUE;
					break;
				}				
			}
			if( duplicateTool )
				continue;				
			
			//map with the RAW data for this tool
			Map mapTool;
			mapTool.setInt("ToolIndex", nIndexTool);
			mapTool.setDouble("Position", dPosition);
			mapBeam.appendMap("Tool", mapTool);
		}
		
		for( int j=0;j<arPpOpening.length();j++ ){
			PlaneProfile ppOpening = arPpOpening[j];
			
			//If the tool is found it has index 2
			int nIndexTool = 2;
			
			//Find the position
			for( int k=0;k<arPtBm.length();k++ ){
				Point3d ptBm = arPtBm[k];
				//Point must be in profile
				if( ppOpening.pointInProfile(ptBm) != _kPointInProfile )
					continue;
				
				//Create a temporary planeProfile
				PlaneProfile ppTmp = ppOpening;
				PlaneProfile ppTmpA = ppOpening;
				PlaneProfile ppTmpB = ppOpening;
				ppTmpA.transformBy(vyEl * U(100));
				ppTmpB.transformBy(-vyEl * U(100));
				ppTmp.unionWith(ppTmpA);
				ppTmp.unionWith(ppTmpB);
				
				//Find the closest point
				Point3d ptTool = ppTmp.closestPointTo(ptBm);
				
				//Tool must be on beam, not outside
				if( (vxBm.dotProduct((ptBmMin - vxBm * U(2)) - ptTool) * vxBm.dotProduct((ptBmMax + vxBm * U(2)) - ptTool)) > 0 ){
					ptTool.vis(1);
					continue;
				}
				ptTool.vis(3);
				
				double dPosition = vxBm.dotProduct(ptTool - ptBmMin);
				dPosition = round(dPosition);
				
				//Update toolposition if index ==2 and position is not beamlength or 0
				// must be within 2 mm of one of the ends.. otherwise the tool is seen as invalid
				if( nIndexTool == 2 ){
					if( abs(dPosition - dRoundedBeamLength) < dMillingDepth ) // end
						dPosition = dRoundedBeamLength;
					else if( dPosition < dMillingDepth ) // start
						dPosition = 0;
					else // invalid
						continue;
				}

				//map with the RAW data for this tool
				Map mapTool;
				mapTool.setInt("ToolIndex", nIndexTool);
				mapTool.setDouble("Position", dPosition);
				mapBeam.appendMap("Tool", mapTool);
			}
		}
		
		//Add beam information
		mapBeam.setString("Name", bm.subLabel());
		mapBeam.setDouble("Size", round(el.dBeamWidth()));
		mapBeam.setDouble("Length", dRoundedBeamLength);
		
		//Add the beam to the Element map
		mapElement.appendMap("Beam", mapBeam);		
	}
}

//Add project information
mapElement.setString("Name", projectNumber());	
//Add the element to the RAW map
mapRAW.appendMap("Element", mapElement);

//Map used as input for the RAW-file generator
_Map.setMap("Settings", mapSettings);
_Map.setMap("RAW", mapRAW);

//Data for function to create the RAW files
String strAssemblyPath = _kPathHsbInstall + "\\Utilities\\HenMRAW\\HenMRAW.dll";
String strType = "hsbSoft.HenM.Log.RawFile";
String strFunction = "CreateRawFile";

//Create the RAW files
Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, _Map);

//Job's done
eraseInstance();














#End
#BeginThumbnail













#End
