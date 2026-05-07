#Version 8
#BeginDescription
1.0 18.05.2021 HSB-11866: initial Author: Marsel Nakuci

This tsl is only executed by the shopdraw engine and to use it one
needs to append it to the ruleset of a multipage style.
TSL will create angular dimensions of the outer planeprofile of the genbeam
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//region <History>
// #Versions
// Version 1.0 18.05.2021 HSB-11866: initial Author: Marsel Nakuci

/// <insert Lang=en>
/// Select entities
/// </insert>

// <summary Lang=en>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
// TSL will create angular dimensions of the outer planeprofile of the genbeam
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "sd_BevelAnglesGenbeam")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|RecalcKey|") (_TM "|UserPrompt|"))) TSLCONTENT
//endregion

//region Constants 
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
	String sDisabled = T("<|Disabled|>");
//end Constants//endregion

//region Properties	
	String sStereotypes[0], sChainStereotypes[0];
	{ 
		String styles[] = MultiPageStyle().getAllEntryNames();
		for (int i=0;i<styles.length();i++) 
		{ 
			MultiPageStyle mps(styles[i]);
			String stereotypes[0];
//			stereotypes= mps.getListOfStereotypeOverridesChainDim();
//			for (int j=0;j<stereotypes.length();j++) 
//			{ 
//				if (sStereotypes.findNoCase(stereotypes[j],-1)<0)
//					sStereotypes.append(stereotypes[j]); 			 
//			}//next j	
			
//			stereotypes = mps.getListOfStereotypeOverridesChainDim();
			stereotypes = mps.getListOfStereotypeOverrides();
			for (int j=0;j<stereotypes.length();j++) 
			{ 
				if (sStereotypes.findNoCase(stereotypes[j],-1)<0)
					sStereotypes.append(stereotypes[j]); 			 
			}//next j	
		}//next i
		sStereotypes = sStereotypes.sorted();
		sStereotypes.insertAt(0, "*");	
		sStereotypes.insertAt(0,sDisabled);	
	}
	String sStereotypeName = T("|Stereotype| ");
	PropString sStereotype(nStringIndex++, sStereotypes, sStereotypeName);	
	sStereotype.setDescription(T("|Defines the stereotype of a local chain dimension.|"));
	sStereotype.setCategory(category);		
//End Properties//endregion 

//region bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
	// silent/dialog
		if (_kExecuteKey.length()>0)
		{
			String sEntries[] = TslInst().getListOfCatalogNames(scriptName());
			if (sEntries.findNoCase(_kExecuteKey,-1)>-1)
				setPropValuesFromCatalog(_kExecuteKey);
			else
				setPropValuesFromCatalog(sLastInserted);
		}
	// standard dialog
		else
			showDialog();
		//
		_Entity.append(getEntity());
		_Pt0 = getPoint();
		return;
	}
// end on insert	__________________//endregion

//region mapIO: support property dialog input via map on element creation
	{
		int bHasPropertyMap = _Map.hasMap("PROPSTRING[]");
		if (_bOnMapIO)
		{ 
			if (bHasPropertyMap)
				setPropValuesFromMap(_Map);	
			showDialog();
			_Map = mapWithPropValues();
			return;
		}
		else if (bHasPropertyMap)
		{ 
			setPropValuesFromMap(_Map);
		}
		if (_bOnElementDeleted)
		{
			eraseInstance();
			return;
		}
		else if (_bOnElementConstructed && bHasPropertyMap)
		{ 
			setPropValuesFromMap(_Map);
			_Map = Map();
		}
	}
//End mapIO: support property dialog input via map on element creation//endregion 

//region Get dependencies
// // Viewport Data: declare the view data, later passed in through the entCollector
	ViewData viewDatas[0];	
	Entity entDefine;// declare the defining entity
	Entity entCollector;// declare the multipage entity
	
// shopdraw mode
	if (_Map.hasMap("Generation") && _Entity.length()>0)
	{
		entDefine = _Entity[0];

	// Viewport Data: get entCollector from map
		Map map = _Map.getMap("Generation");	
		entCollector=map.getEntity("entCollector");				
	}
// model / debug
	else if (_Entity.length()>0)
	{ 
		entDefine = _Entity[0];
	}
	
// error reporting
	if (!entDefine.bIsValid())
	{
		reportMessage("\n" + scriptName() + ": " +T("|Could not find defining entity.|"));
		eraseInstance();
		return;
	}	
	
// starting debug report
	if(bDebug)reportMessage("\n\n**** " + scriptName() + " Starting...");

// collect viewData from the entCollector
	if (entCollector.bIsValid())
	{
		Map mapViewData =entCollector.subMapX("RuleSetData");
		viewDatas = ViewData().convertFromSubMap(mapViewData, "VIEWDATA[]",0);
		if(bDebug)reportMessage("\n	The entCollector was found and has passed in data of " +viewDatas.length()+ " viewDatas");
	}		
//End Get dependencies//endregion 

CoordSys csEnt;
Body bdDef = entDefine.realBody();
Quader qdr;
if (entDefine.bIsKindOf(GenBeam()))
{
	GenBeam ent =(GenBeam)entDefine;
	csEnt = CoordSys(ent.ptCen(), ent.vecX(), ent.vecY(), ent.vecZ());
	qdr = Quader(csEnt.ptOrg(), csEnt.vecX(), csEnt.vecY(), csEnt.vecZ(), ent.solidLength(), ent.solidWidth(), ent.solidHeight(), 0, 0, 0);
}
else
{ 
	reportMessage("\n" + scriptName() + ": " +entDefine.typeDxfName() + T("|is not a supported.|"));
	return;
}

GenBeam gb = (GenBeam)entDefine;
Vector3d vecX = csEnt.vecX();
Vector3d vecY = csEnt.vecY();
Vector3d vecZ = csEnt.vecZ();
Point3d ptCen = csEnt.ptOrg();
vecX.vis(ptCen, 1);
vecY.vis(ptCen, 5);
vecZ.vis(ptCen, 3);
// view directions (front, top, side)
Vector3d vecXviews[]={vecX,vecX, vecY};
Vector3d vecYviews[]={vecZ,vecY,vecZ};

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
String strParentKey = String(scriptName());
//

for (int iV=0;iV<vecXviews.length();iV++) 
{ 
	Vector3d vecXview = vecXviews[iV];
	Vector3d vecYview = vecYviews[iV];
	Vector3d vecZview = vecXview.crossProduct(vecYview);
	
//	PlaneProfile pp = bdDef.getSlice(Plane(ptCen, vecZview));
	PlaneProfile pp = bdDef.shadowProfile(Plane(ptCen, vecZview));
	
	PLine plsNoOp[] = pp.allRings(true, false);
	PLine plOuter = plsNoOp[0];
	plOuter.vis(1);
	Point3d pts[] = plOuter.vertexPoints(false);// only once
	pts.append(pts[1]);
	
	for (int iP=1;iP<pts.length()-1;iP++) 
	{ 
		// add angular request
		Point3d ptCenter = pts[iP];
		double dB = U(100);	
		Vector3d vec = pts[iP - 1] - pts[iP];vec.normalize();
		Point3d ptXLine1 = ptCenter+vec*dB;
		vec = pts[iP+1] - ptCenter;vec.normalize();
		Point3d ptXLine2 = ptCenter+vec*dB;
		
		DimRequestAngular dr(strParentKey, ptCenter, ptXLine1, ptXLine2, (ptXLine1+ptXLine2)/2); 
		dr.setStereotype(sStereotype);
		dr.addAllowedView(vecZview,TRUE);//vView
		dr.vis(0);
		addDimRequest(dr);
	}//next iP
}//next iV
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
  <lst nm="VersionHistory[]" />
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End