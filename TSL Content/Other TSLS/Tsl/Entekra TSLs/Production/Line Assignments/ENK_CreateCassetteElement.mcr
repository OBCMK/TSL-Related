#Version 8
#BeginDescription
Creates an element around the selected beams and assigns it to the current group.

User to enter:
- Name of Component
- Select Subtype
- Set Dimension Style to Entekra Design


Modified by: Mick Kelly [mick.kelly@entekra.com]
Date: 18.11.2020 -  version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords Stairs

#BeginContents
/*
* date: 18.11.2020 by Mick Kelly (mick.kelly@entekra.com)
* version 1.0: Release Version - created from hsb_CreateElement
*
*/


//basics and props
	U(1,"mm");
	
	///////////////////////////////////////////////////////////////////////////////////////////////////// Read User XML /////////////////////////////////////////////////////////////////////////////////////////////////////


String sPathSubT= _kPathHsbCompany+"\\Abbund\\ENK_SubtypesCassettes.xml";

String sFindSubT=findFile(sPathSubT);

if (sFindSubT=="")
{
	reportNotice("\n Contact mick.kelly to confirm file exists");
	eraseInstance();
	return;
}

Map mp1SubT;
mp1SubT.readFromXmlFile(sPathSubT);

String sSubT[0];

if (mp1SubT.hasMap("SUBTYPE[]"))
{
	Map mpSubTs=mp1SubT.getMap("SUBTYPE[]");
	for(int i=0; i<mpSubTs.length(); i++)
	{
		Map mpSubT=mpSubTs.getMap(i);
		if (mpSubT.getString("SUBTYPE")!="SUBTYPE List")
			sSubT.append(mpSubT.getString("SUBTYPE"));
	}
}

if (sSubT.length()==0)
{
	reportNotice("\n Contact mick.kelly");
	eraseInstance();
	return;
}


///////////////////////////////////////////////////////////////////////////////////////////////////// Read User XML /////////////////////////////////////////////////////////////////////////////////////////////////////

	PropString sCompName(1,"",T("Element Name"));	
	PropString sNotes(2,sSubT,T("Assign SubType"));
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	
					
//on insert
	if (_bOnInsert)
	{	
		Group gr = _kCurrentGroup;
		if ( (gr.namePart(0)=="") || (gr.namePart(1)=="") ) {
			reportMessage("\n" + T("Make a floor group current before inserting this TSL."));
			eraseInstance(); return;
		}

		showDialog();
		
		if ( sCompName == "" ) {
			reportMessage("\n" + T("*************************************ACTION CANCELLED: YOU MUST ENTER A COMPONENT NAME*************************************"));
			eraseInstance(); return;
		}
		
			if ( sNotes == "" ) {
			reportMessage("\n" + T("*************************************ACTION CANCELLED: YOU MUST SELECT THE LINE ASSIGNMENT*************************************"));
			eraseInstance(); return;
		}
					
		
		_Pt0 = _PtU;

		PrEntity ssE(T("Select a set of beams and sheets"), Entity());	
//		ssE.addAllowedClass(Sheet());		
//		ssE.addAllowedClass(TslInst());	
		
  		if (ssE.go()){
	 		Entity ents[0];
    			_Entity = ssE.set();
		}
		
		Vector3d vx, vy, vz;
		Beam bmAux;
		
		for (int i=0;i<_Entity.length();i++) 
		{ 
			if(_Entity[i].bIsKindOf(Beam())) 
			{
				bmAux=(Beam) _Entity[i];		
				break;
			}
		}//next i
		
		Point3d ptOrigen;
		int bOriginSet;
		
		if (_Entity.length()>0 && bmAux.bIsValid())
		{
			vz = bmAux.vecD(_ZU);	
			vx = bmAux.vecX();
			vy = vx.crossProduct(vz);
			vx.normalize();
			vy.normalize();
			vz.normalize();
			ptOrigen=bmAux.ptCen()+vz*bmAux.dD(vz)*0.5;		
			bOriginSet = true;
		}
		else
		{
			vx = _XU;
			vy = _YU;
			vz = _ZU;
			ptOrigen=_PtU;
		}
		
		//standards
		
		Plane pn(ptOrigen, vz);
		
		// get PP
		PlaneProfile pp;
		
		for (int i = 0 ; i < _Entity.length(); i++)
		{
			if(! bOriginSet)
			{
				CollectionEntity ce = (CollectionEntity)_Entity[i];
				
				if(! ce.bIsValid())
				{
					ptOrigen = getPoint(T("|Get origin point|"));
					Point3d pt = getPoint(T("|Get secound point for x-directionof the element|"));
					
					vx = Vector3d(pt - ptOrigen);
					vy = vz.crossProduct(vx);
					vz = vx.crossProduct(vy);
				}
				else
				{
					CoordSys cs = ce.coordSys();
					
					if(_ZW.dotProduct(cs.vecZ()) > _ZW.dotProduct(cs.vecY()))
						vz = cs.vecZ();
					else
						vz = cs.vecY();
					
					vx = cs.vecX();
					vy = vx.crossProduct(vz);
					
					Body bd = ce.realBody();
					Point3d pts[] = bd.extremeVertices(vz);
					
					if(pts.length() > 0)
					{
						ptOrigen = cs.ptOrg() + vz * abs(vz.dotProduct(pts.last() - cs.ptOrg()));
					}
					else					
						ptOrigen = cs.ptOrg();					
				}
				
				vx.normalize();
				vy.normalize();
				vz.normalize();
				
				bOriginSet = true;
				
				pn = Plane(ptOrigen, vz);
			}
			
			PlaneProfile ppEnt;
			
//			ppEnt = _Entity[i].realBody().extractContactFaceInPlane(pn, U(500));
			ppEnt = _Entity[i].realBody().shadowProfile(pn);
			Point3d ptOrg;
			if (pp.area() < U(10)){
				ptOrg = ppEnt.coordSys().ptOrg();
				pp = ppEnt;
				
			}
			else{
				
				LineSeg ls = ppEnt.extentInDir(vx);	
				double dShrink = abs(vx.dotProduct(ptOrg - ls.ptMid()));
				pp.shrink(	-dShrink);
				ppEnt.shrink(	-dShrink);
				pp.unionWith(ppEnt);	
				pp.shrink(dShrink);
				}
		}
		
		// find outer contour
		PLine pl, plAllContour[0];
		plAllContour = pp.allRings();
		
		for (int i = 0 ; i < plAllContour.length(); i++)
			if (plAllContour[i].area() > pl.area())
				pl = plAllContour[i];
		
		
		if (pl.area() < U(10) || !PlaneProfile(pl).coordSys().vecZ().isParallelTo(vz))
		{
			eraseInstance(); 
			return;	
		}
		
	// Define the direction of the beams 
		LineSeg seg = pp.extentInDir(vx);
		double dX = abs(vx.dotProduct(seg.ptEnd() - seg.ptStart()));
		double dY = abs(vy.dotProduct(seg.ptEnd() - seg.ptStart()));
		Vector3d vecDir = (dX > dY)? vx : vy;
		
		//create the element
		gr.setNamePart(2,sCompName);
		ElementRoof er;
		er.dbCreate(gr,pl);	
		er.setVecY(vecDir);
		er.setVecZ(vz);
		er.setSubType(sNotes);		
		_Element.append(er);
		_Element[0].setInformation("Manufactured Element");
		
		// append entities
		for (int i = 0 ; i < _Entity.length(); i++)
		{ 
			_Entity[i].assignToElementGroup(_Element[0], TRUE, 0, 'Z');
			GenBeam gbm = (GenBeam) _Entity[i];
			if (gbm.bIsValid())
			{ 
				gbm.setPanhand(_Element[0]);
			}
		}
		
		// relocate _Pt0 and grip
		Point3d ptPl[0];
		ptPl = pl.vertexPoints(TRUE);
		_Pt0.setToAverage(ptPl);
		return;
		//eraseInstance();	
	}// end on insert
	//________________________________________________________________________________________________
	

	if (_Entity.length()<1)
	{
		eraseInstance();
		return;
	}
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

// check element length
	if (_Element.length() < 1)
	{
		Group gr = _kCurrentGroup;
		if ( (gr.namePart(0)=="") || (gr.namePart(1)=="") ) {
			reportMessage("\n" + T("Make a floor group current before inserting this TSL."));
			eraseInstance();
			return;
		}		
		
		Beam bmAux=(Beam) _Entity[0];
		
		if (_Entity.length()>0 && bmAux.bIsValid())
		{
			vz = bmAux.vecD(_ZU);	
			vx = bmAux.vecX();
			vy = vx.crossProduct(vz);
			vx.normalize();
			vy.normalize();
			vz.normalize();			
		}
		else
		{
			vx = _XU;
			vy = _YU;
			vz = _ZU;	
		}	
		
		PLine pl;
		for (int i = 0; i < _PtG.length();i++)
			pl.addVertex(_PtG[i]);
		pl.close();
			
		//create the element
		gr.setNamePart(2,sCompName);
		ElementRoof er;
		er.dbCreate(gr,pl);
		er.setVecY(vy);
		er.setVecZ(vz);				
		_Element.append(er);
		_Element[0].setInformation("Manufactured Element");
		
		// append entities
		for (int i = 0 ; i < _Entity.length(); i++)
			_Entity[i].assignToElementGroup(_Element[0], TRUE, 0, 'Z');	
		// append sheets
		for (int i = 0 ; i < _Sheet.length(); i++)
			_Sheet[i].assignToElementGroup(_Element[0], TRUE, 0, 'Z');
			
		//reset Grips
		_PtG.setLength(0);	
	}


	
// declare standards
	Element el = _Element[0];
	if (!el.bIsValid())
	{
		eraseInstance();
		return;
	}



	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - ptOrg);
	
	if(_PtG.length()< 1)
		_PtG.append(_Pt0 + (vx+vy+vz) * U(100));
		
//Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
	dp.draw(PLine(_Pt0, _PtG[0]));
	dp.draw(sCompName, _PtG[0], vx, vy, 1,0,_kDeviceX);
	double dTxtHeight = dp.textHeightForStyle	("O",sDimStyle);
	dp.textHeight(0.5 * 	dTxtHeight);		
	dp.draw(sNotes, _PtG[0], vx, vy, 1,-5,_kDeviceX);	
	assignToElementGroup(_Element[0], TRUE, 5, 'I');		

	eraseInstance();
	return;

#End
#BeginThumbnail


#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End