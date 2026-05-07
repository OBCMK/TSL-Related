#Version 8
#BeginDescription
version value="1.7" date="27.09.2019" author="marsel.nakuci@hsbcad.com"

HSB-5439: display of second beam not possible if only one beam
HSB-5439: initialize grip point _PtG[0] with _Pt0 
HSB-5439: for two genbeams take vec0 from first beam and vec1 from second beam 
HSB-5439 Bug in HSB-5388 was fixed so now don't need the map to save genBeams 
HSB-5439 fix geometry of strap
HSB-5439 improve behaviour and make it similar to sympson strongtie 
HSB-5439 working version
HSB-5439 initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
/// <History>//region
/// <version value="1.7" date="27.09.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439: display of second beam not possible if only one beam </version>
/// <version value="1.6" date="27.09.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439: initialize grip point _PtG[0] with _Pt0 </version>
/// <version value="1.5" date="16.09.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439: for two genbeams take vec0 from first beam and vec1 from second beam </version>
/// <version value="1.4" date="10.09.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439: Bug in HSB-5388 was fixed so now don't need the map to save genBeams </version>
/// <version value="1.3" date="10.09.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439 fix geometry of strap </version>
/// <version value="1.2" date="08.09.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439 improve behaviour and make it similar to sympson strongtie </version>
/// <version value="1.1" date="30.08.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439 working version </version>
/// <version value="1.0" date="28.08.2019" author="marsel.nakuci@hsbcad.com"> HSB-5439 initial </version>
/// </History>

/// <insert Lang=en>
/// Select entity, select properties or catalog entry and press OK
/// </insert>

/// <summary Lang=en>
/// This tsl creates straps between 2 genBeams that form 90 degree angle between each other
/// plane from the first genbeam finds the planes from the 2nd genbeam that are normal to this plane.
/// Direction of the strap is defined from the commmon vector of 2 planes
/// </summary>

/// commands
// command to insert a G-connection
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "hsbCullenRst1Strap")) TSLCONTENT
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|RecalcKey|") (_TM "|UserPrompt|"))) TSLCONTENT
//endregion


//region constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	// read a potential mapObject defined by hsbDebugController
	{ 
		MapObject mo("hsbTSLDev" ,"hsbTSLDebugController");
		if (mo.bIsValid()){Map m = mo.map(); for (int i=0;i<m.length();i++) if (m.getString(i)==scriptName()){bDebug = true;	break;}}
		if(bDebug)reportMessage("\n"+ scriptName() + " starting " + _ThisInst.handle());		
	}
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
	
//end constants//endregion
	
	
//region properties
	
	double dX[] ={ U(400), U(848), U(1350)};
	double dY[] ={ U(200), U(235), U(235)};
	
	String sTypeName = T("|Type|");
	String sTypes[] ={ "RST1", "RST2", "RST3"};
	PropString sType(nStringIndex++, sTypes, sTypeName);
	sType.setDescription(T("|Defines the Type|"));
	sType.setCategory(category);
	
	String sWidthStrapName = T("|WidthStrap|");
	PropDouble dWidthStrap(nDoubleIndex++, U(40), sWidthStrapName);	
	dWidthStrap.setDescription(T("|Defines the WidthStrap|"));
	dWidthStrap.setCategory(category);
	
//End properties//endregion 
	
	
// bOnInsert//region
	if (_bOnInsert)
	{
		if (insertCycleCount() > 1) { eraseInstance(); return; }
		
	// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();

		if (sKey.length() > 0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for (int i = 0; i < sEntries.length(); i++)
				sEntries[i] = sEntries[i].makeUpper();
			if (sEntries.find(sKey) >- 1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(sLastInserted);
		}
		else
			showDialog();
		
		// prompt for the selection of genBeams
		
		// prompt for entities
			Entity ents[0];
			GenBeam gBeams[0];
			PrEntity ssE(T("|Select genBeam(s)|"), GenBeam());
			if (ssE.go())
				ents.append(ssE.set());
			
			if (ents.length() < 1)
			{ 
				reportMessage(TN("|Select at least one genBeam (beam, sheet or panel)|"));
				eraseInstance();
				return;
			}
			
		// get point (grip point needed to define the position of the connection)
			Point3d pt = getPoint(TN("|Select the Point|"));
						
			// initialize _Pt0 with pt
			_Pt0 = pt;
			// save the point at the grip points
			if (_PtG.length() == 0)
			{ 
				_PtG.append(pt);
			}
			else
			{
				_PtG[0] = pt;
			}
			
			for (int i = 0; i < ents.length(); i++)
			{ 
				GenBeam gb = (GenBeam) ents[i];
				if (gb.bIsValid())
				{ 
					_GenBeam.append(gb);
				}
				if (_GenBeam.length() == 2)
				{ 
					// 2 genBeams found, dont append any more
					break;
				}
			}//next i
			
			// initialize indices in _Map
			// index for side at genBeam1, 1or -1
			_Map.setInt("iVdir", 1);
			// index for side at genBeam2
			_Map.setInt("iVdir1", 1);
			
			// index for placing X at genBeam2 or genBeam1, 0 or 1
			_Map.setInt("iSide", 1);
			
		return;
	}
// end on insert	__________________//endregion


//region validate
	
	if (_GenBeam.length() < 1)
	{ 
		reportMessage(TN("|no genBeam (beam, sheet, panel) found|"));
		eraseInstance();
		return;
	}
	
//End validate//endregion

_GenBeam[0].envelopeBody().vis(1);
//_GenBeam[1].envelopeBody().vis(2);


//region flip beams
	
	if (_GenBeam.length() == 2)
	{ 
		// 2 genBeams, have the command flipGenBeams
		// Trigger flipGenBeams//region
		String sTriggerflipGenBeams = T("|flip genBeams|");
		addRecalcTrigger(_kContext, sTriggerflipGenBeams );
		if (_bOnRecalc && (_kExecuteKey == sTriggerflipGenBeams || _kExecuteKey == sDoubleClick))
		{
			// swap 0 with 1
			_GenBeam.swap(0, 1);
			// trigger recalculation
			setExecutionLoops(2);
			return;
		}//endregion		
	}
	
//End flip beams//endregion


//region add or remove genBeams
	
	if (_GenBeam.length() < 2)
	{ 
		// Trigger addGenBeam//region
		String sTriggeraddGenBeam = T("|Add genBeam|");
		addRecalcTrigger(_kContext, sTriggeraddGenBeam );
		if (_bOnRecalc && (_kExecuteKey == sTriggeraddGenBeam))
		{
			GenBeam genBeamSelected = getGenBeam(TN("|Select the genBeam|"));
			
			if (_GenBeam[0] != genBeamSelected)
			{
				// selected genBeam new, append in _GenBeam
				_GenBeam.append(genBeamSelected);
			}
			setExecutionLoops(2);
			return;
		}//endregion
	}
	
	if (_GenBeam.length() == 2)
	{ 
		// Trigger removeGenBeam//region
		String sTriggerremoveGenBeam = T("|Remove genBeam|");
		addRecalcTrigger(_kContext, sTriggerremoveGenBeam );
		if (_bOnRecalc && (_kExecuteKey==sTriggerremoveGenBeam))
		{
			// get genBeam	
			GenBeam gb = getGenBeam(TN("|Select the genBeam|"));
			int iFound = (_GenBeam.find(gb));
			
			if (iFound >- 1)
			{ 
				// remove from array
				_GenBeam.removeAt(iFound);
			}
			
			setExecutionLoops(2);
			return;
		}//endregion	
	}
	
//End add or remove beam//endregion 
	
	
// Trigger flipAtgenBeam1//region
	String sTriggerflipAtgenBeam1 = T("|flip At genBeam 1|");
	addRecalcTrigger(_kContext, sTriggerflipAtgenBeam1 );
	if (_bOnRecalc && (_kExecuteKey == sTriggerflipAtgenBeam1 || _kExecuteKey == sDoubleClick))
	{
		if (_Map.hasInt("iVdir"))
		{ 
			int iVdir = _Map.getInt("iVdir");
			iVdir *= -1;
			_Map.setInt("iVdir", iVdir);
		}
		
		setExecutionLoops(2);
		return;
	}//endregion
	
// Trigger flipAtgenBeam2//region
	String sTriggerflipAtgenBeam2 = T("|flip At genBeam 2|");
	addRecalcTrigger(_kContext, sTriggerflipAtgenBeam2 );
	if (_bOnRecalc && (_kExecuteKey==sTriggerflipAtgenBeam2 || _kExecuteKey==sDoubleClick))
	{
		if(_Map.hasInt("iVdir1"))
		{ 
			int iVdir1 = _Map.getInt("iVdir1");
			iVdir1 *= -1;
			_Map.setInt("iVdir1", iVdir1);
		}
		
		setExecutionLoops(2);
		return;
	}//endregion
	
// Trigger swapXY//region
	String sTriggerswapXY = T("|swap X-Y|");
	addRecalcTrigger(_kContext, sTriggerswapXY );
	if (_bOnRecalc && (_kExecuteKey==sTriggerswapXY || _kExecuteKey==sDoubleClick))
	{
		if(_Map.hasInt("iSide"))
		{ 
			int iSide = _Map.getInt("iSide");
			iSide *=-1;
			_Map.setInt("iSide", iSide);
		}
		
		setExecutionLoops(2);
		return;
	}//endregion		
	
	
//region evaluate

	if(_PtG.length()<1)
	{ 
		// if TSL is created from another TSL, there is no insert so the ptg
		// must be initialized with _Pt0
		_PtG.append(_Pt0);
//		// no point was defined
//		eraseInstance();
//		return;
	}
	_Pt0.vis(4);
	
//End evaluate //endregion 
	
	
//region if _Pt0 is changed, _PtG[0] should not change and it must keep its position
	
	if(_bOnDbCreated)
	{ 
		_Map.setPoint3d("_PtG0", _PtG[0], _kAbsolute);
	}
	
	if (_kNameLastChangedProp != "_PtG0")
	{ 
		// get the saved ptg0
		if(_Map.hasPoint3d("_PtG0"))
		{ 
			_PtG[0] = _Map.getPoint3d("_PtG0");
		}
	}
	_Map.setPoint3d("_PtG0", _PtG[0], _kAbsolute);
	_PtG[0].vis(3);
	
//End if _Pt0 is changed, _PtG[0] should not change and it must keep its position//endregion 
	
	
//region data of properties
	
	int iSelectedType = sTypes.find(sType);

//End data of properties//endregion 
	
	
//region some data for first beam
	
	GenBeam gb = _GenBeam[0];
	Vector3d vecX = gb.vecX();
	Vector3d vecY = gb.vecY();
	Vector3d vecZ = gb.vecZ();
	Point3d ptCen = gb.ptCen();
	Point3d ptCenSolid = gb.ptCenSolid();
	double dLength = gb.solidLength();
	double dWidth = gb.solidWidth();
	double dHeight = gb.solidHeight();
	
//End some data//endregion 
	
//region 6 bounding planes for the first beam
	
	// first genBeam
	double dDimExtrems[] ={ .5 * dLength, .5 * dLength,
							.5 * dWidth, .5 * dWidth,
							.5 * dHeight, .5 * dHeight};
	Vector3d vecExtrems[] ={ vecX, - vecX, vecY ,- vecY, vecZ ,- vecZ};
	Plane planes[0];
	for (int i = 0; i < 6; i++)
	{
		planes.append(Plane(ptCenSolid + dDimExtrems[i] * vecExtrems[i], vecExtrems[i]));
	}
	Quader qd(ptCenSolid, vecX, vecY, vecZ, dLength, dWidth, dHeight);
	qd.vis(4);
	
	
//End bounding planes of 2 genBeams//endregion  
	
	
//region 2planes where connection will be generated
	
	Plane plane0;
	Vector3d vec0;
	Plane plane1;
	Vector3d vec1;
	
//End 2planes where connection will be generated//endregion 
	
	
if (_GenBeam.length() == 1)
{ 
	// index of first plane
	// index of second plane
	int iPlaneClosest = - 1;
	int iPlaneClosest1 = - 1;
	// only one beam
	double dDistMin = 10e12;
	for (int i = 0; i < planes.length(); i++)
	{ 
		for (int j = 0; j < planes.length(); j++)
		{ 
			// dont consider parallel planes
			if (abs(abs(vecExtrems[i].dotProduct(vecExtrems[j])) - 1) < dEps)
			{ 
				// parallel planes
				continue;
			}
			// line between two planes
			int iHasIntersection = planes[i].hasIntersection(planes[j]);
			if ( ! iHasIntersection)
			{ 
				// no intersection
				continue;
			}
			Line ln = planes[i].intersect(planes[j]);
			double dDist = (ln.closestPointTo(_PtG[0]) - _PtG[0]).length();
			
			if (dDist < dDistMin)
			{ 
				dDistMin = dDist;
				iPlaneClosest = i;
				iPlaneClosest1 = j;
			}
		}
	}
	
	// closest plane between i and j
	plane0 = planes[iPlaneClosest];
	vec0 = vecExtrems[iPlaneClosest];
	plane1 = planes[iPlaneClosest1];
	vec1 = vecExtrems[iPlaneClosest1];
	if ((plane1.closestPointTo(_PtG[0]) - _PtG[0]).length() < 
		(plane0.closestPointTo(_PtG[0]) - _PtG[0]).length())
	{ 
		plane0 = planes[iPlaneClosest1];
		vec0 = vecExtrems[iPlaneClosest1];
		plane1 = planes[iPlaneClosest];
		vec1 = vecExtrems[iPlaneClosest];
	}
	
	// project _Pt0 to the edge
	Line ln = plane0.intersect(plane1);
	_Pt0 = ln.closestPointTo(_Pt0);
	
}
else
{ 
	// has second genBeam
	GenBeam gb1 = _GenBeam[1];
	
	Vector3d vecX1 = gb1.vecX();
	Vector3d vecY1 = gb1.vecY();
	Vector3d vecZ1 = gb1.vecZ();
	Point3d ptCen1 = gb1.ptCen();
	Point3d ptCenSolid1 = gb1.ptCenSolid();
	
	// genBeam2
	double dLength1 = gb1.solidLength();
	double dWidth1 = gb1.solidWidth();
	double dHeight1 = gb1.solidHeight();
	double dDimExtrems1[] ={ .5 * dLength1, .5 * dLength1,
							.5 * dWidth1, .5 * dWidth1,
							.5 * dHeight1, .5 * dHeight1};
	Vector3d vecExtrems1[] ={ vecX1, - vecX1, vecY1 ,- vecY1, vecZ1 ,- vecZ1};
	Plane planes1[0];
	for (int i = 0; i < 6; i++)
	{
		planes1.append(Plane(ptCenSolid1 + dDimExtrems1[i] * vecExtrems1[i], vecExtrems1[i]));
	}
	Quader qd1(ptCenSolid1, vecX1, vecY1, vecZ1, dLength1, dWidth1, dHeight1);
	qd1.vis(7);
	
	//region get the closest edge with the grip point
	
	
	// index of first plane at genBeam0
	// index of second plane  at genBeam1
	int iPlaneClosest = - 1;
	int iPlaneClosest1 = - 1;
	double dDistMin = 10e12;
	for (int i = 0; i < planes.length(); i++)
	{ 
		for (int j = 0; j < planes1.length(); j++)
		{ 
			// dont consider parallel planes
			if (abs(abs(vecExtrems[i].dotProduct(vecExtrems1[j])) - 1) < dEps)
			{ 
				// parallel planes
				continue;
			}
			
			// line between two planes
			int iHasIntersection = planes[i].hasIntersection(planes1[j]);
			if ( ! iHasIntersection)
			{ 
				// no intersection
				continue;
			}
			Line ln = planes[i].intersect(planes1[j]);
			double dDist = (ln.closestPointTo(_PtG[0]) - _PtG[0]).length();
			
			if (dDist < dDistMin)
			{ 
				dDistMin = dDist;
				iPlaneClosest = i;
				iPlaneClosest1 = j;
			}
		}//next j
	}//next i
	
	// closest plane between i and j
	plane0 = planes[iPlaneClosest];
	vec0 = vecExtrems[iPlaneClosest];
	plane1 = planes1[iPlaneClosest1];
	vec1 = vecExtrems1[iPlaneClosest1];
//	if ((plane1.closestPointTo(_PtG[0]) - _PtG[0]).length() < 
//		(plane0.closestPointTo(_PtG[0]) - _PtG[0]).length())
//	{ 
//		plane0 = planes1[iPlaneClosest1];
//		vec0 = vecExtrems1[iPlaneClosest1];
//		plane1 = planes[iPlaneClosest];
//		vec1 = vecExtrems[iPlaneClosest];
//	}
	
//End get the closest edge with the grip point//endregion 

//region line between 2 planes
	
	Line ln = plane0.intersect(plane1);
	_Pt0 = ln.closestPointTo(_Pt0);
	
//End line between 2 planes//endregion 

}
	
//region create 3d part
	int iSide = 1;
	if (_Map.hasInt("iSide"))
	{
		iSide = _Map.getInt("iSide");
	}
	Vector3d vDir = iSide*vec0.crossProduct(vec1);
	Vector3d vDir1 = -vDir;
	
	int iVdir = 1;
	int iVdir1 = 1;
	
	if (_Map.hasInt("iVdir"))
	{
		iVdir = _Map.getInt("iVdir");
	}
	if (_Map.hasInt("iVdir1"))
	{
		iVdir1 = _Map.getInt("iVdir1");
	}
	Vector3d vNormal = iVdir*vec0.crossProduct(vDir);
	Vector3d vNormal1 = iVdir1*vec1.crossProduct(vDir1);
	Body bd;
	Display dp(252);
	{ 
		vec0.vis(_Pt0, 3);
		
		PLine plShape(vec0);
		Point3d pt = _Pt0;
		plShape.addVertex(pt);
		
		pt += vDir * dWidthStrap;
		plShape.addVertex(pt);
		plShape.vis(4);
		
		pt += vDir * 0.2 * dWidthStrap + vNormal * 0.2 * dWidthStrap;
		plShape.addVertex(pt);
		plShape.vis(4);
		
		pt += vDir * (dY[iSelectedType] - 0.2*dWidthStrap);
		plShape.addVertex(pt);
		plShape.vis(4);
		pt += 0.8*dWidthStrap * vNormal;
		plShape.addVertex(pt);
		plShape.vis(4);
		
		pt -= vDir * dY[iSelectedType];
		plShape.addVertex(pt);
		plShape.vis(4);
		
		plShape.close();
		plShape.vis(4);
		Body bd0(plShape, vec0 * U(1.2), 1);
		bd0.vis(5);
		bd.addPart(bd0);
		
		// display number
		{
			PlaneProfile pp(plShape);
			// get extents of profile
			LineSeg seg = pp.extentInDir(vDir);
			Point3d ptText = seg.ptMid();
			dp.draw("1", ptText, vDir, vNormal,0,0);
		}
	}
	{  
		PLine plShape(vec1);
		Point3d pt = _Pt0 - vDir1 * dWidthStrap;
		plShape.addVertex(pt);
		
		pt += vDir1 * dWidthStrap;
		plShape.addVertex(pt);
		plShape.vis(4);
		
		pt += vDir1 * 0.2 * dWidthStrap + vNormal1 * 0.2 * dWidthStrap;
		plShape.addVertex(pt);
		plShape.vis(4);
		
		pt += vDir1 * (dX[iSelectedType] - dY[iSelectedType] - 1.2 * dWidthStrap);
		plShape.addVertex(pt);
		plShape.vis(4);
		
		pt += 0.8*dWidthStrap * vNormal1;
		plShape.addVertex(pt);
		plShape.vis(4);
		
		pt -= vDir1 * (dX[iSelectedType] - dY[iSelectedType] - dWidthStrap);
		plShape.addVertex(pt);
		plShape.vis(4);
		plShape.close();
		plShape.vis(4);
		Body bd1(plShape, vec1 * U(1.2), 1);
		bd1.vis(5);
		bd.addPart(bd1);
		
		// display number
		{
			PlaneProfile pp(plShape);
			// get extents of profile
			LineSeg seg = pp.extentInDir(vDir1);
			Point3d ptText = seg.ptMid();
			dp.draw("2", ptText, vDir1, vNormal1,0,0);
		}
	}
	
	dp.draw(bd);
	
//End create 3d part//endregion 
#End
#BeginThumbnail



#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End