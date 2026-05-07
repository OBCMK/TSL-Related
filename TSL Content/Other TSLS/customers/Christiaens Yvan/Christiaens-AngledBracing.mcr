#Version 7
#BeginDescription
TM 14 nov'07 changed default value from N to Y
AS 15 nov'07 find beam left and beam right in a more robust way








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents


U(25,1);

//Props
String sYesNo[]={T("Yes"),T("No")};
int arNYesNo[] = {_kYes, _kNo};
PropDouble dDistFromEdge(0, U(176.78), T("Distance to edge"));
PropString sLeftTop(0,sYesNo,T("Left Top"),0);
PropString sLeftBottom(1,sYesNo,T("Left Bottom"),0);
PropString sRightTop(2,sYesNo,T("Right Top"),0);
PropString sRightBottom(3,sYesNo,T("Right Bottom"),0);
PropInt nColor(0,32,"New beams color");

double dAngle = 45;

int nLeftTop = arNYesNo[sYesNo.find(sLeftTop,1)];
if( _Map.hasInt("LEFTTOP") ){
	nLeftTop = _Map.getInt("LEFTTOP");
	sLeftTop.set(sYesNo[arNYesNo.find(nLeftTop)]);
	_Map.removeAt("LEFTTOP",TRUE);
}
int nLeftBottom = arNYesNo[sYesNo.find(sLeftBottom,1)];
if( _Map.hasInt("LEFTBOTTOM") ){
	nLeftBottom = _Map.getInt("LEFTBOTTOM");
	sLeftBottom.set(sYesNo[arNYesNo.find(nLeftBottom)]);
	_Map.removeAt("LEFTBOTTOM",TRUE);
}
int nRightTop = arNYesNo[sYesNo.find(sRightTop,1)];
if( _Map.hasInt("RIGHTTOP") ){
	nRightTop = _Map.getInt("RIGHTTOP");
	sRightTop.set(sYesNo[arNYesNo.find(nRightTop)]);
	_Map.removeAt("RIGHTTOP",TRUE);
}
int nRightBottom = arNYesNo[sYesNo.find(sRightBottom,1)];
if( _Map.hasInt("RIGHTBOTTOM") ){
	nRightBottom = _Map.getInt("RIGHTBOTTOM");
	sRightBottom.set(sYesNo[arNYesNo.find(nRightBottom)]);
	_Map.removeAt("RIGHTBOTTOM",TRUE);
}

if (_bOnInsert) 
{	
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	showDialogOnce("|_Default|");
	PrEntity ssE("\nSelect elements(s)",Element());
	if (ssE.go()) 
	{ 
		Entity ents[0]; 
		ents = ssE.set(); 
	
		for (int i=0; i<ents.length(); i++) 
		{
        		Element el = (Element)ents[i];     
			_Element.append(el);	
      		}
  	}	
	return;
}

if(_Element.length()==0){
	reportMessage("\nNo element selected");
	eraseInstance();
	return
}

if( _bOnElementConstructed ){
	
	for(int i=0;i<_Element.length();i++)
	{
		Element el=_Element[i];
		CoordSys csEl=el.coordSys();
		Vector3d vx=csEl.vecX();
		Vector3d vy=csEl.vecY();
		Vector3d vz=csEl.vecZ();
	
		Beam bmAll[]=el.beam();	
		if(bmAll.length()==0){
			reportMessage("\n"+T("No beams are attached to this element"));
			return
		}
		
		Beam bmRight, bmLeft; //bm right & left when wall is viewed the iconside view
		Beam bmTopLeft, bmTopRight, bmBottomLeft, bmBottomRight; //top & bottom beams can be splited, so left and right beams can have different top & bottom beams
		Beam bmVertical[]=vx.filterBeamsPerpendicularSort(bmAll);
	
		//Parameters for new beams
		double dBeamWidth, dBeamHeight;
		Point3d ptIns;
		double dRotationAngle;
		Vector3d vecNewBeamX, vecNewBeamY; 
	
		//left, right beams
		if(bmVertical.length()==0){
			reportMessage("\n"+T("No vertical beams are attached to this element"));
			return
		}
	
		int bBmLeftSet = FALSE;
		for( int i=0;i<(bmVertical.length() -1);i++ ){
			Beam bmThis = bmVertical[i];
			Beam bmNext = bmVertical[i+1];
			
			double dDist = abs(vx.dotProduct(bmNext.ptCen() - bmThis.ptCen()));
			if( dDist >= dDistFromEdge + .5 * (bmThis.dD(vx) + bmNext.dD(vx)) ){
				bmLeft = bmThis;
				bBmLeftSet = TRUE;
				break;
			}
		}
		if( !bBmLeftSet ){
			reportWarning(T("No beam found at the left side of the element"));
			return;
		}
		
		int bBmRightSet = FALSE;
		for( int i=(bmVertical.length()-1);i>1;i-- ){
			Beam bmThis = bmVertical[i];
			Beam bmNext = bmVertical[i-1];
			
			double dDist = abs(vx.dotProduct(bmNext.ptCen() - bmThis.ptCen()));
			if( dDist >= dDistFromEdge + .5 * (bmThis.dD(vx) + bmNext.dD(vx)) ){
				bmRight = bmThis;
				bBmRightSet = TRUE;
				break;
			}
		}
		if( !bBmRightSet ){
			reportWarning(T("No beam found at the right side of the element"));
			return;
		}
	
		//Top&bottom beams Left side
		Beam bmLeftContact[]=bmLeft.filterBeamsTConnection(bmAll,U(0.1),0);
		if( bmLeftContact.length() < 2 ){
			reportWarning(T("No beam found on left-top or left-bottom"));
			return;
		}
		if(bmLeftContact[0].ptCen().Z()<bmLeftContact[1].ptCen().Z()){
			bmTopLeft=bmLeftContact[1];
			bmBottomLeft=bmLeftContact[0];
		}
		else{
			bmTopLeft=bmLeftContact[0];
			bmBottomLeft=bmLeftContact[1];
		}
				
		//Top&bottom beams Right side
		Beam bmRightContact[]=bmRight.filterBeamsTConnection(bmAll,0.001,0);
		if( bmRightContact.length() < 2 ){
			reportWarning(T("No beam found on right-top or right-bottom"));
			return;
		}
		if(bmRightContact[0].ptCen().Z()<bmRightContact[1].ptCen().Z()){
			bmTopRight=bmRightContact[1];
			bmBottomRight=bmRightContact[0];
		}
		else{
			bmTopRight=bmRightContact[0];
			bmBottomRight=bmRightContact[1];
		}
	
		//creating angled beams LEFT-TOP side
		if(nLeftTop){
			//find creation parameters for new angled beam
			ptIns=bmLeft.ptCen()+vx*.5*(bmLeft.dD(vx) + dDistFromEdge)+vy*.5*(bmRight.dL() - dDistFromEdge);
			dRotationAngle=dAngle+180;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmLeft.dD(vx);
			dBeamHeight=bmLeft.dD(vz);
			//create new beam
			Beam bmNewLeftTop;
			bmNewLeftTop.dbCreate(ptIns,vecNewBeamX,vecNewBeamY,vz, U(75,3), dBeamWidth, dBeamHeight, 1, -1, 0);
			bmNewLeftTop.setColor(nColor);
			bmNewLeftTop.stretchDynamicTo(bmTopLeft);
			bmNewLeftTop.stretchDynamicTo(bmLeft);
			bmNewLeftTop.assignToElementGroup(el,1,0,'Z');
		}
	
		//creating angled beams LEFT-BOTTOM side
		if(nLeftBottom){
		//find creation parameters for new angled beam
			ptIns=bmLeft.ptCen()+vx*.5*(bmLeft.dD(vx) + dDistFromEdge)-vy*.5*(bmRight.dL() - dDistFromEdge);
			dRotationAngle=180-dAngle;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmLeft.dD(vx);
			dBeamHeight=bmLeft.dD(vz);
			//create new beam
			Beam bmNewLeftBottom;
			bmNewLeftBottom.dbCreate(ptIns,vecNewBeamX,vecNewBeamY,vz, U(75,3), dBeamWidth, dBeamHeight, 1, 1, 0);
			bmNewLeftBottom.setColor(nColor);
			bmNewLeftBottom.stretchDynamicTo(bmBottomLeft);
			bmNewLeftBottom.stretchDynamicTo(bmLeft);
			bmNewLeftBottom.assignToElementGroup(el,1,0,'Z');
		}

		//creating angled beams RIGHT-TOP side
		if(nRightTop){
			//find creation parameters for new angled beam
			ptIns=bmRight.ptCen()-vx*.5*(bmRight.dD(vx) + dDistFromEdge)+vy*.5*(bmRight.dL() - dDistFromEdge);
			dRotationAngle=360-dAngle;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmRight.dD(vx);
			dBeamHeight=bmRight.dD(vz);
			//create new beam
			Beam bmNewRightTop;
			bmNewRightTop.dbCreate(ptIns,vecNewBeamX,vecNewBeamY,vz, U(75,3), dBeamWidth, dBeamHeight, 1, 1, 0);
			bmNewRightTop.setColor(nColor);
			bmNewRightTop.stretchDynamicTo(bmTopRight);
			bmNewRightTop.stretchDynamicTo(bmRight);
			bmNewRightTop.assignToElementGroup(el,1,0,'Z');
		}
	
		if(nRightBottom){
			//creating angled beams RIGHT-BOTTOM side
			//find creation parameters for new angled beam
			ptIns=bmRight.ptCen()-vx*.5*(bmRight.dD(vx) + dDistFromEdge)-vy*.5*(bmRight.dL() - dDistFromEdge);
			dRotationAngle=dAngle;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmRight.dD(vx);
			dBeamHeight=bmRight.dD(vz);
			//create new beam
			Beam bmNewRightBottom;
			bmNewRightBottom.dbCreate(ptIns,vecNewBeamX,vecNewBeamY,vz, U(75,3), dBeamWidth, dBeamHeight, 1, -1, 0);
			bmNewRightBottom.setColor(nColor);
			bmNewRightBottom.stretchDynamicTo(bmBottomRight);
			bmNewRightBottom.stretchDynamicTo(bmRight);
			bmNewRightBottom.assignToElementGroup(el,1,0,'Z');
		}
		
	}	
}






































#End
#BeginThumbnail












#End
