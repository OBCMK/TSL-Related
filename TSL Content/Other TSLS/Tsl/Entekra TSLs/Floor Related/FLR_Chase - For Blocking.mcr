#Version 8
#BeginDescription
Modified by: Mick Kelly
date: 29.04.2019 Version 2.0

Version 3.0 22-11-2022 Add visualisation in the client. Ronald van Wijngaarden
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 1
#KeyWords 
#BeginContents
/*
* V1.1_Jan 30 2014__Enhanced display and changed property text to diameter
* V1.2__Sept 9 2014__Changed grip editing behavior
* V1.3__Sept 18 2014__Stores information to _Map for DXF Export
* V1.4__Nov 14 2016__Uses Z offset
* V1.5__Jan 4 2017__Added oval shape. Work on angles as well
*
* Modified by: Mick Kelly
* date: 29.04.2019
* version 2.0: Introduction of _kDevice to ensure Test is readable for OD plots
*
*/

//#Versions
//3.0 22-11-2022 Add visualisation in the client. Ronald van Wijngaarden


	Unit(1,"inch"); // script uses inch
	int sProp=1,dProp=1,iProp=1;
	double dTH = U(1.5);
	
	String arYN[]={"Yes","No"};
	
	String arShapes[]={"Rectangular","Round","Oval"};
	PropString stShape(sProp++,arShapes,"Shape");
	PropDouble dW(dProp++,U(12),"Width");
	PropDouble dH(dProp++,U(4),"Height/Diameter");
	
	PropDouble dZOff(dProp++,U(0),"Offset From Center");
	
	String arJoistsFindOptions[]={"All Floor Joists","Only Element Joists"};
	PropString stJoistFind(sProp++, arJoistsFindOptions, "Joists to use",1);
	
	PropString stKeepPerp(sProp++,arYN,"Keep Perpendicular",0);
	
	PropString stDim(sProp++, _DimStyles, "DimStyle");

//__Insertion	
	if (_bOnInsert ) {
		
		if(insertCycleCount()>1)eraseInstance();
		
		showDialog();
	
		_PtG.append(getPoint("\nSelect start point"));
		Point3d ptLast = _PtG[0];
	
		while (1) {
			PrPoint ssP2("\nSelect next point",ptLast); 
			if (ssP2.go()==_kOk) { // do the actual query
				ptLast = ssP2.value(); // retrieve the selected point
				_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
				break;
			}
		}
	
		ElementRoof elR = getElementRoof("\nSelect a reference Element");
		
		double dElev=U(0);
		
		if(elR.bIsValid())
		{	
			dElev = elR.ptOrg().Z();
			
			_Element.append(elR);
		}
		
	
		Plane pnW(Point3d(0,0,dElev),_ZW);
		_PtG= pnW.projectPoints(_PtG);
		_Pt0.setToAverage(_PtG);
		
		Vector3d vBm(_PtG[0]-_PtG[1]);
		vBm.normalize();
		
		Vector3d vOff=vBm.crossProduct(_ZW);
	}
	
//__Validation	
	
	ElementRoof elR;
	
	if(_Element.length() > 0){
		ElementRoof entElR=(ElementRoof)_Element[0];
		if(entElR.bIsValid())elR=entElR;
		else
		{
			reportMessage("\nNo valid element for TSL '" + scriptName() + "'");
			eraseInstance();
			return;
		}
	}
	
	assignToElementGroup(elR,TRUE,0,'Z');
	

//__Get proper group and elements
	Group gEl = elR.elementGroup();
	Group g(gEl.namePart(0) + "\\" + gEl.namePart(1));
	g.addEntity(_ThisInst);
	
//__Reset grips if needed
	if(_kNameLastChangedProp == "_Pt0")
	{
		_PtG[0] = Point3d(_Map.getDouble("mpPtG0\\dX"),_Map.getDouble("mpPtG0\\dY"),_Map.getDouble("mpPtG0\\dZ"));
		_PtG[1] = Point3d(_Map.getDouble("mpPtG1\\dX"),_Map.getDouble("mpPtG1\\dY"),_Map.getDouble("mpPtG1\\dZ"));
		
		Vector3d vOff(_Map.getDouble("mpVecY\\dX"),_Map.getDouble("mpVecY\\dY"),_Map.getDouble("mpVecY\\dZ"));
		vOff.normalize();
		
		Line ln0(_Pt0,vOff.crossProduct(_ZW));
		
		_PtG[0] = Line(_PtG[0],vOff).closestPointTo(ln0);
		_PtG[1] = Line(_PtG[1],vOff).closestPointTo(ln0);
		
		_Pt0.setToAverage(_PtG);
	}
	if(_kNameLastChangedProp.left(4) == "_PtG")
	{
		Vector3d vOff(_Map.getDouble("mpVecY\\dX"),_Map.getDouble("mpVecY\\dY"),_Map.getDouble("mpVecY\\dZ"));
		vOff.normalize();
		
		Line ln0(_Pt0,vOff.crossProduct(_ZW));
		
		_PtG[0] = ln0.closestPointTo(_PtG[0]);
		_PtG[1] = ln0.closestPointTo(_PtG[1]);
		
		_Pt0.setToAverage(_PtG);
	}
	if(stKeepPerp == arYN[0])
	{
		if(_kNameLastChangedProp == "_PtG1")
		{
			_PtG[0] = Line(_PtG[1],elR.vecX()).closestPointTo(_PtG[0]);
		}
		else
		{
			_PtG[1] = Line(_PtG[0],elR.vecX()).closestPointTo(_PtG[1]);
		}
	}

	
	_PtG = Plane(elR.ptOrg() -( elR.dBeamWidth()/2 - dZOff) * elR.vecZ() , elR.vecZ()).projectPoints(_PtG);

//__Vectors

	Vector3d vBmX=(_PtG[0]-_PtG[1]); vBmX.normalize();
	Vector3d vBmY=_ZW.crossProduct(vBmX); //vBmY.normalize();
	Vector3d vBmZ=vBmY.crossProduct(vBmX); //vBmZ.normalize();
	
//__Display	
	String arStLT[0];
	arStLT.append(_LineTypes);
	
	Display dp(5);
	dp.dimStyle(stDim);
	dp.showInDxa(true);
	dp.textHeight(dTH);
	if(arStLT.find("HIDDEN"))dp.lineType("HIDDEN");
	
	if(_PtG.length()!=2)eraseInstance();
	
	double dLsOff=dW;
	if(stShape==arShapes[1])dLsOff = dH;
	LineSeg ls(_PtG[0],_PtG[1]);
	ls.transformBy(vBmY*dLsOff/2);
	dp.draw(ls);
	ls.transformBy(-vBmY*dLsOff);
	dp.draw(ls);
	
//__Store points to be used later one
	_Map.setDouble("mpPtG0\\dX",_PtG[0].X());
	_Map.setDouble("mpPtG0\\dY",_PtG[0].Y());
	_Map.setDouble("mpPtG0\\dZ",_PtG[0].Z());
	
	_Map.setDouble("mpPtG1\\dX",_PtG[1].X());
	_Map.setDouble("mpPtG1\\dY",_PtG[1].Y());
	_Map.setDouble("mpPtG1\\dZ",_PtG[1].Z());
	
	_Map.setDouble("mpVecY\\dX",vBmY.X());
	_Map.setDouble("mpVecY\\dY",vBmY.Y());
	_Map.setDouble("mpVecY\\dZ",vBmY.Z());
	
	_Map.setDouble("dChaseWidth",dLsOff);
	
//__Reset _Pt0
	LineSeg lsPt0(_PtG[0] - vBmX*dTH,_PtG[1] + vBmX*dTH);
	_Pt0 = lsPt0.closestPointTo(_Pt0);
	
	//__Do Plan view text
	Vector3d vTest(_YW-(_XW*0.8));

	Vector3d vxTxt=vBmX,vyTxt=-vBmY;
	double dAngleTest=vyTxt.angleTo(vTest);
	if(dAngleTest>90){
		vxTxt=-vBmX;
		vyTxt=vBmY;
	}
	vxTxt=vyTxt.crossProduct(_ZW);

	//Point3d ptText = _Pt0+vyTxt*1.5*dTH;
	String stTxt = stShape;
	int shape = arShapes.find(stShape);
	if(shape == 2 && abs(dW-dH)<U(0.125))
	{
		shape = 1;
	}
	stTxt = arShapes[shape];
	
	stTxt.makeUpper();
	
	String stZ = "";
	if(dZOff > U(0))stZ = "(+" + String().formatUnit(dZOff, stDim) + " Center Offset)";
	else if(dZOff < U(0)) stZ = "(" + String().formatUnit(dZOff, stDim) + "Center Offset)";
	
	if(stShape == arShapes[0])
	{
		stTxt = stTxt + " (" + String().formatUnit(dW,stDim) + "x" + String().formatUnit(dH,stDim) + stZ + ")";
	}
	else
	{
		stTxt = stTxt + " (" + String().formatUnit(dH,stDim) + " DIA" + stZ + ")";
	}
	dp.draw(stTxt.makeUpper(),_Pt0,vxTxt,vyTxt,0,0,_kDevice);
	
//__Generate Hole
	
	
	
	//__Body to find joists
	Body bd(_PtG[0], _PtG[1], U(.25));
	bd.vis(3);
	Beam arBm[0];
	if(stJoistFind == arJoistsFindOptions[0])
	{
		Entity entsG[]=g.collectEntities(TRUE, Beam(), _kModelSpace);
		for(int i=0;i<entsG.length();i++)
		{
			Beam bm=(Beam)entsG[i];
			if(bm.bIsValid())arBm.append(bm);
		}
	}
	else
	{
		arBm = elR.beam();
	}	
	

	for(int i=0;i<arBm.length();i++)
	{
		Beam bm=(Beam)arBm[i];
		if(!bm.bIsValid())continue;
		
		//Get proper point for tooling on beam
		Line lnRef(_Pt0, vBmX);
		Plane pnBm(bm.ptCen(),bm.vecY());
		if(!lnRef.hasIntersection(pnBm))continue;
		
		Point3d ptRefBeam = lnRef.intersect(pnBm,0);
		
		//__Create tools
		double dL = (_PtG[0]-_PtG[1]).length()*2;
		BeamCut bc(_Pt0,vBmX,vBmY,vBmZ,dL,dW,dH);
		Drill drill(_PtG[1],vBmX,dL,dH/2);
		
		//__Oval items
		double dSmallest = dW<dH?dW:dH;
		Point3d ptD1=_PtG[1]+vBmY*(dW/2-dSmallest/2)+vBmZ*(dH/2-dSmallest/2);
		Point3d ptD2=_PtG[1]-vBmY*(dW/2-dSmallest/2)-vBmZ*(dH/2-dSmallest/2);
		Drill dr1(ptD1,vBmX,dL,dSmallest/2);
		Drill dr2(ptD2,vBmX,dL,dSmallest/2);
		BeamCut bc2(_Pt0,vBmX,vBmY,vBmZ,dL,dW-dSmallest,dH);
		if(dW<dH) bc2 = BeamCut(_Pt0,vBmX,vBmY,vBmZ,dL,dW,dH-dSmallest);
		
		
		if(stKeepPerp == arYN[0] && !bm.vecX().isPerpendicularTo(vBmX))continue;
				
		Body bdReal = bm.envelopeBody();
		bdReal.vis(1);
		if(bd.hasIntersection(bdReal) )
		{
			//if(bm.vecX().isPerpendicularTo(vBmX))
			if(true)
			{
				//easy
				if(shape == 0)bm.addTool(bc);
				else if(shape == 1) bm.addTool(drill);
				else
				{
					bm.addTool(dr1);
					bm.addTool(dr2);
					bm.addTool(bc2);
				}
			}
			else
			{
				
				
			}
		}
	}

		

	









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
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add visualisation in the client." />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="11/22/2022 10:14:01 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End