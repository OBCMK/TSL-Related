#Version 8
#BeginDescription
version value="1.1" date="29.10.2019" author="marsel.nakuci@hsbcad.com" 

HSB-5438 fix bug at hardware export
HSB-5438 initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords Cullen, aws, acoustic, wall, strap, kingspan
#BeginContents
/// <History>//region
/// <version value="1.1" date="29.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5438 fix bug at hardware export </version>
/// <version value="1.0" date="27.10.2019" author="marsel.nakuci@hsbcad.com"> HSB-5438 initial </version>
/// </History>

/// <insert Lang=en>
/// Select entity, select properties or catalog entry and press OK
/// </insert>

/// <summary Lang=en>
/// This tsl creates Cullen Acoustic Wall Strap
/// </summary>

/// commands
// command to insert a G-connection
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "hsbCullenAWS")) TSLCONTENT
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
	
	String sProduct = "AWS-";
	String sProductCodes[0];
	
	sProductCodes.append(sProduct + "50");
	sProductCodes.append(sProduct + "65");
	sProductCodes.append(sProduct + "75");
	
	String sProductCodeName=T("|Product Code|");	
	PropString sProductCode(nStringIndex++, sProductCodes, sProductCodeName);	
	sProductCode.setDescription(T("|Defines the Product Code|"));
	sProductCode.setCategory(category);
	
	double dCavitys[] ={ U(50), U(65), U(75)};

//End properties//endregion 
	
// bOnInsert//region
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
					
	// silent/dialog
		String sKey = _kExecuteKey;
		sKey.makeUpper();

		if (sKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			for(int i=0;i<sEntries.length();i++)
				sEntries[i] = sEntries[i].makeUpper();	
			if (sEntries.find(sKey)>-1)
				setPropValuesFromCatalog(sKey);
			else
				setPropValuesFromCatalog(sLastInserted);					
		}	
		else	
			showDialog();
		
		// prompt the selection of genbeams
		int iCount = 0;
		while (iCount < 20)
		{ 
			// prompt the genBeam selection
			Entity ents[0];
			GenBeam gBeams[0];
			PrEntity ssE(T("|Select genBeam(s)|"), GenBeam());
			if (ssE.go())
				ents.append(ssE.set());
				
			if (ents.length() < 2)
			{ 
				reportMessage(TN("|Select at least two genBeams (beam, sheet or panel)|"));
				eraseInstance();
				return;
			}
			
			// get point (grip point needed to define the position of the connector)
			Point3d pt = getPoint(TN("|Select the Point|"));
			
			// initialize _Pt0 with pt
			_Pt0 = pt;
			iCount++;
			
			// create TSL
			TslInst tslNew;			Vector3d vecXTsl = _XW;	Vector3d vecYTsl = _YW;
			GenBeam gbsTsl[] = { };	Entity entsTsl[] = { };	Point3d ptsTsl[] = { _Pt0, pt};
			int nProps[]={};		double dProps[]={};	String sProps[]={};
			Map mapTsl;
			
			// pass on the properties
			sProps.append(sProductCode);
			
			for (int i = 0; i < ents.length(); i++)
			{ 
				GenBeam gb = (GenBeam) ents[i];
				if (gb.bIsValid())
				{ 
					gbsTsl.append(gb);
				}
				if (gbsTsl.length() == 2)
				{ 
					// 2 genBeams found, dont append any more
					break;
				}
			}//next i
		
			tslNew.dbCreate(scriptName(), vecXTsl, vecYTsl, gbsTsl, entsTsl, ptsTsl, nProps, dProps, sProps, _kModelSpace, mapTsl);
		}
		
		eraseInstance();
		return;
	}	
// end on insert	__________________//endregion


//region validate
	
	if (_GenBeam.length() != 2)
	{ 
		// no beam in selection
		reportMessage(TN("|two beams needed|"));
		eraseInstance();
		return;
	}
	
//End validate//endregion 


setKeepReferenceToGenBeamDuringCopy(_kAllBeams);

//region some data
	
	GenBeam gb = _GenBeam[0];
	Vector3d vecX = gb.vecX();
	Vector3d vecY = gb.vecY();
	Vector3d vecZ = gb.vecZ();
	Point3d ptCen = gb.ptCen();
	Point3d ptCenSolid = gb.ptCenSolid();
	double dLength = gb.solidLength();
	double dWidth = gb.solidWidth();
	double dHeight = gb.solidHeight();
	
	vecX.vis(ptCen, 1);
	vecY.vis(ptCen, 3);
	vecZ.vis(ptCen, 150);
	ptCen.vis(10);
	
	GenBeam gb1 = _GenBeam[1];
	Vector3d vecX1 = gb1.vecX();
	Vector3d vecY1 = gb1.vecY();
	Vector3d vecZ1 = gb1.vecZ();
	Point3d ptCen1 = gb1.ptCen();
	Point3d ptCenSolid1 = gb1.ptCenSolid();
	double dLength1 = gb1.solidLength();
	double dWidth1 = gb1.solidWidth();
	double dHeight1 = gb1.solidHeight();
	
	vecX1.vis(ptCen, 1);
	vecY1.vis(ptCen, 3);
	vecZ1.vis(ptCen, 150);
	ptCen1.vis(10);
	
//End some data//endregion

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
	
//End evaluate//endregion 

//region 6 bounding planes for the first beam
	
	double dDimExtrems[] ={ .5 * dLength, .5 * dLength,
							.5 * dWidth, .5 * dWidth,
							.5 * dHeight, .5 * dHeight};
	Vector3d vecExtrems[] ={ vecX, - vecX, vecY ,- vecY, vecZ ,- vecZ};
	Plane planes[0];
	for (int i = 0; i < 6; i++)
	{ 
		planes.append(Plane(ptCenSolid + dDimExtrems[i] * vecExtrems[i], vecExtrems[i]));
//		planes[i].vis(5);
	}//next i
	
	Quader qd(ptCenSolid, vecX, vecY, vecZ, dLength, dWidth, dHeight);
	qd.vis(4);
	
	
	double dDimExtrems1[] ={ .5 * dLength1, .5 * dLength1,
							.5 * dWidth1, .5 * dWidth1,
							.5 * dHeight1, .5 * dHeight1};
	Vector3d vecExtrems1[] ={ vecX1, - vecX1, vecY1 ,- vecY1, vecZ1 ,- vecZ1};
	Plane planes1[0];
	for (int i = 0; i < 6; i++)
	{ 
		planes1.append(Plane(ptCenSolid1 + dDimExtrems1[i] * vecExtrems1[i], vecExtrems1[i]));
//		planes[i].vis(5);
	}//next i
	
	Quader qd1(ptCenSolid1, vecX1, vecY1, vecZ1, dLength1, dWidth1, dHeight1);
	qd1.vis(3);
	
//End bounding planes of 2 genBeams//endregion 

//region validate quader positions
	// check if quaders parallel
	int iOK = true;
	Vector3d vX1 = qd1.vecD(qd.vecX());
	Vector3d vY1 = qd1.vecD(qd.vecY());
	Vector3d vZ1 = qd1.vecD(qd.vecZ());

	//checks if vectors parallel	
	if (abs(abs(vX1.dotProduct(qd.vecX())) - 1) > 0.1*dEps ||
		abs(abs(vY1.dotProduct(qd.vecY())) - 1) > 0.1*dEps ||
		abs(abs(vZ1.dotProduct(qd.vecZ())) - 1) > 0.1*dEps)
	{ 
		// not parallel
		reportMessage(TN("|genbeams not parallel|"));
		eraseInstance();
		return;
	}
	if ( ! vX1.isParallelTo(qd.vecX()) || 
		 ! vY1.isParallelTo(qd.vecY()) ||
		 ! vZ1.isParallelTo(qd.vecZ()) )
	{ 
	  	// not parallel
		reportMessage(TN("|genbeams not parallel|"));
		eraseInstance();
		return;
	}
		
	// genbeams are parallel toward eachother
	
//End validate quader positions//endregion 

int iIndexSelected = sProductCodes.find(sProduct);

//region get the closest edge with the 2 beams
	
	// 1- find all pairs of planes from genbeam and genbeam1 that are in same plane 
	// 2- filter all valid edges from pairs of planes , 
	//    those with segment that have common range and are close enough
	// 3- for all edges save the 2 planes thay are created from
	
	// possible plane couples
	Plane planesPossible[0];
	Plane planesPossible1[0];
	// index of planes
	int iPossible[0];
	int iPossible1[0];
	
	for (int i = 0; i < planes.length(); i++)
	{ 
		for (int j = 0; j < planes1.length(); j++)
		{ 
			// see if parallel
			//checks if vectors parallel	
			
			if (abs(abs(vecExtrems[i].dotProduct(vecExtrems1[j])) - 1) > dEps)
			{ 
				// not parallel
				continue;
			}
			if (vecExtrems[i].dotProduct(vecExtrems1[j]) < 0)
			{ 
				// opsite sides
				continue;
			}
			if((planes1[j].closestPointTo(planes[i].ptOrg())-planes[i].ptOrg()).length()>dEps)
			{ 
				// planes not at same level
				continue;
			}
			planesPossible.append(planes[i]);
			planesPossible1.append(planes1[j]);
			iPossible.append(i);
			iPossible1.append(j);
		}//next j
	}//next i
	
	if (planesPossible.length() == 0)
	{ 
		reportMessage(TN("|no common plane found|"));
		eraseInstance();
		return;
	}
	
	// 2 planes for edge at first beam
	Plane plane1;
	int index1;
	Plane plane2;
	int index2;
	// 2 planes for edge at second beam
	Plane plane11;
	int index11;
	Plane plane12;
	int index12;
	
	double dCavity = dCavitys[sProductCodes.find(sProductCode)];
	
	// distance from ptg of middle edge
	double dDistMinPtg = U(10e10);
	
	Line lnBetween;
	int iFound = false;
	for (int i=0;i<planes.length();i++) 
	{ 
		Plane pli = planes[i];
		if (iPossible.find(i) < 0)
		{ 
			continue;
		}
		// index of i in array iPossible
		int iIndex = iPossible.find(i);
		for (int j=0;j<planes.length();j++) 
		{ 
			Plane plj = planes[j];
			//checks if vectors parallel	
			if (abs(abs(vecExtrems[i].dotProduct(vecExtrems[j])) - 1) < dEps)
			{ 
				// parallel, no edge
				continue;
			}
			int iHasIntersection = pli.hasIntersection(plj);
			if ( ! iHasIntersection)
			{ 
				// no intersection
				continue;
			}
			Line ln = pli.intersect(plj);
			//-------------------
			for (int ii=0;ii<planes1.length();ii++) 
			{ 
				Plane plii = planes1[ii];
				if (iPossible1.find(ii) < 0)
				{ 
					continue;
				}
				int iIndex1 = iPossible1.find(ii);
				if (iIndex != iIndex1)
				{ 
					continue;
				}
				for (int jj=0;jj<planes1.length();jj++) 
				{ 
					Plane pljj = planes1[jj];
					//checks if vectors parallel	
					if (abs(abs(vecExtrems1[ii].dotProduct(vecExtrems1[jj])) - 1) < dEps)
					{ 
						// parallel, no edge
						continue;
					}
					int iHasIntersection = plii.hasIntersection(pljj);
					if ( ! iHasIntersection)
					{ 
						// no intersection
						continue;
					}
					Line ln1 = plii.intersect(pljj);
					
					//checks if vectors parallel	
					if (abs(abs(ln.vecX().dotProduct(ln1.vecX())) - 1) > dEps)
					{ 
						// not parallel
						continue;
					}
					// check if edges have a common range
					Point3d pt1 = gb.ptCen() - .5 * qd.dD(ln.vecX())*ln.vecX();
					Point3d pt2 = gb.ptCen() + .5 * qd.dD(ln.vecX())*ln.vecX();
					
					Point3d pt11 = gb1.ptCen() - .5 * qd1.dD(ln.vecX())*ln.vecX();
					Point3d pt12 = gb1.ptCen() + .5 * qd1.dD(ln.vecX())*ln.vecX();
//					pt1.vis(4);
//					pt2.vis(4);
//					pt11.vis(4);
//					pt12.vis(4);
					
					if (abs((pt1 - pt12).dotProduct(ln.vecX())) >= 
							(abs((pt1 - pt2).dotProduct(ln.vecX())) + abs((pt11 - pt12).dotProduct(ln.vecX()))))
					{ 
						continue;
					}
					
					// parallel lines, check the distance from each other and the tolerance
					// vector from 1 edge to the other 
					Vector3d vec12 = ln1.ptOrg() - ln.closestPointTo(ln1.ptOrg());
					double dDist = (vec12).length();
					if (abs(dDist-dCavity)<dEps)
					{ 
						Line lnMiddle(ln.ptOrg() + .5 * vec12,ln.vecX());
						double dDistPtg = (lnMiddle.closestPointTo(_PtG[0]) - _PtG[0]).length();
						
						if (dDistPtg < dDistMinPtg)
						{ 
							// distance between 2 edges
							dDistMinPtg = dDistPtg;
							plane1 = pli;index1 = i;
							plane2 = plj;index1 = j;
							
							plane11 = plii;index11 = ii;
							plane12 = pljj;index12 = jj;
							// line between 2 parallel edges
							lnBetween = lnMiddle;
							iFound = true;
						}
					}
				}//next jj
			}//next ii
		}//next j
	}//next i
	_PtG[0].vis(3);
	if ( ! iFound)
	{ 
		reportMessage(TN("|distance between genbeams not correct|"));
		eraseInstance();
		return;
	}
	
//End get the closest edge with the 2 beams//endregion 

//region line between 2 edges
	
	Line lnEdge = plane1.intersect(plane2);
	Line lnEdge1 = plane11.intersect(plane12);
	
	lnEdge.vis(2);
	lnEdge1.vis(2);
	lnBetween.vis(3);
	Line ln = lnBetween;
	if(_kNameLastChangedProp=="_Pt0")
	{ 
		reportMessage(TN("|pt0 moved|"));
		_Pt0 = ln.closestPointTo(_Pt0);
	}
	else if (_kNameLastChangedProp == "_PtG0")
	{ 
		// grip point was moved
		// project ptg at the edge found
		_PtG[0] = ln.closestPointTo(_PtG[0]);
		_Pt0 = _PtG[0];
	}
	// if the part is displaced, move the pt0 and ptg0
	// to the found edge
	_Pt0 = ln.closestPointTo(_Pt0);
	_PtG[0] = ln.closestPointTo(_PtG[0]);
	
	_Pt0.vis(4);
	
//End line between 2 edges//endregion 

//region created 3d part
	
	Vector3d vxBody = ln.vecX();
	Vector3d vyBody = vxBody.crossProduct(plane1.normal());
	vyBody.normalize();
	Vector3d vzBody = vxBody.crossProduct(vyBody);
	vzBody.normalize();
	
	double dLPart = U(70);
	double dWPart = dCavity+U(30);
	double dThicknessPart = U(1.2);
	
	Body bd(_Pt0, vxBody,vyBody, vzBody,
					dLPart, dWPart, dThicknessPart,
					0, 0, -1);
	bd.vis(1);
	
	_PtG[0] = _Pt0 + (vxBody * .5 * dLPart);
	
//End created 3d part//endregion 


//region Display
	
	Display dp(252);
	dp.draw(bd);
	
//End Display//endregion 

//region group assignment
	
	assignToLayer("i");
	assignToGroups(Entity(gb));
	
//End group assignment//endregion


//region hardware export
	
// collect existing hardware
	HardWrComp hwcs[] = _ThisInst.hardWrComps();
	
// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
	for (int i=hwcs.length()-1; i>=0 ; i--) 
		if (hwcs[i].repType() == _kRTTsl)
			hwcs.removeAt(i); 
	
// declare the groupname of the hardware components
	String sHWGroupName;
	// set group name
	{ 
	// element
		// try to catch the element from the parent entity
		Element elHW =gb.element(); 
		// check if the parent entity is an element
		if (!elHW.bIsValid())
			elHW = (Element)gb;
		if (elHW.bIsValid()) 
			sHWGroupName=elHW.elementGroup().name();
	// loose
		else
		{
			Group groups[] = _ThisInst.groups();
			if (groups.length() > 0)
				sHWGroupName = groups[0].name();
		}
	}

// add main componnent
	{ 
		
		String sType = "Acoustic Wall Strap";
		HardWrComp hwc(sType, 1); // the articleNumber and the quantity is mandatory
		
		String sManufacturer = "Cullen";
		hwc.setManufacturer(sManufacturer);
		
//			hwc.setModel(sProductCode);
//		hwc.setName(sHWName);
//		hwc.setDescription(sHWDescription);
		String sMaterial = "galvanised mild steel - Z600";
		hwc.setMaterial(sMaterial);
//		hwc.setNotes(sHWNotes);
		
		hwc.setGroup(sHWGroupName);
		hwc.setLinkedEntity(gb);	
		hwc.setCategory(T("|Connector|"));
		hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
		
//			hwc.setDScaleX(U(180));
//			hwc.setDScaleY(U(85));
//			hwc.setDScaleZ(U(1.2));
	// uncomment to specify area, volume or weight
		
	// apppend component to the list of components
		hwcs.append(hwc);
	}
// annular ringshank nails
	{ 
		String sType = "Square Twist Nails";
		HardWrComp hwc(sType, 6); // the articleNumber and the quantity is mandatory
		
		hwc.setGroup(sHWGroupName);
		hwc.setLinkedEntity(gb);
		hwc.setCategory(T("|Connector|"));
		hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
		
		// diameter
		hwc.setDScaleX(U(50));
		hwc.setDScaleY(U(3.35));
	// apppend component to the list of components
		hwcs.append(hwc);
	}
// make sure the hardware is updated
	if (_bOnDbCreated)
		setExecutionLoops(2);
	
	_ThisInst.setHardWrComps(hwcs);
	
//End hardware export//endregion 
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