#Version 7
#BeginDescription
Adds angled bracing to corners (every corner is optional) in Stick framing walls. Angle and color for new beams can be set by user.

v: 1.4: 08-Mei-2007: as@hsb-cad.com: 	Place on bOnElementConstructed
v: 1.3: 05-Apr-2007: dr@hsb-cad.com: 	Only remove tsl if bracing is placed
v: 1.2: 23-Oct-2006: dr@hsb-cad.com: 	New property added: "New beams color" (Default is 32)
v: 1.1: 20-Oct-2006: dr@hsb-cad.com: 	Bracing connect to top or bottom plates instead of connect to stud
v: 1.0: 18-Oct-2006: dr@hsb-cad.com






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
/*	
	only execute on element constructed
	Modified by: Anno Sportel (as@hsb-cad.com)
	Version: 1.4
	Date: 08-May-2007
	
	only remove tsl if bracing is placed
	Modified by: Anno Sportel (as@hsb-cad.com)
	Version: 1.3
	Date: 05-Apr-2007
	
	New property added: "New beams color" (Default is 32)
	Modified by: David Rueda (dr@hsb-cad.com)
	Version: 1.2
	Date: 23-Oct-2006

	Bracing connect to top or bottom plates instead to stud
	Modified by: David Rueda (dr@hsb-cad.com)
	Version: 1.1 
	Date: 20-Oct-2006

	Author: David Rueda (dr@hsb-cad.com)
	Version: 1.0 
  	Date: 18-Oct-2006

*/

U(25,1);

//Props
String sYesNo[]={T("Yes"),T("No")};
int arNYesNo[] = {_kYes, _kNo};
PropDouble dAngle(0,45,T("Angle"));
PropString sLeftTop(0,sYesNo,T("Left Top"),1);
PropString sLeftBottom(1,sYesNo,T("Left Bottom"),1);
PropString sRightTop(2,sYesNo,T("Right Top"),1);
PropString sRightBottom(3,sYesNo,T("Right Bottom"),1);
PropInt nColor(0,32,"New beams color");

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
	showDialogOnce();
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
		Beam bmNextLeft, bmNextRight; //Beams where angled beam will be supported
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
	
		bmLeft=bmVertical[0];
		bmRight=bmVertical[bmVertical.length()-1];

		//Top&bottom beams Left side
		Beam bmLeftContact[]=bmLeft.filterBeamsTConnection(bmAll,0.001,0);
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
		if(bmRightContact[0].ptCen().Z()<bmRightContact[1].ptCen().Z()){
			bmTopRight=bmRightContact[1];
			bmBottomRight=bmRightContact[0];
		}
		else{
			bmTopRight=bmRightContact[0];
			bmBottomRight=bmRightContact[1];
		}
	
		//Next beams (will support angled beam)
		//left
		bmNextLeft=bmVertical[1];
		//right
		bmNextRight=bmVertical[bmVertical.length()-2];
	
		//creating angled beams LEFT-TOP side
		if(nLeftTop){
			//find creation parameters for new angled beam
			ptIns=bmNextLeft.ptCen()-vx*bmNextLeft.dD(vx)*.5+vy*bmNextLeft.dL()*.5;
			dRotationAngle=dAngle+180;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmNextLeft.dD(vx);
			dBeamHeight=bmNextLeft.dD(vz);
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
			ptIns=bmNextLeft.ptCen()-vx*bmNextLeft.dD(vx)*.5-vy*bmNextLeft.dL()*.5;
			dRotationAngle=180-dAngle;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmNextLeft.dD(vx);
			dBeamHeight=bmNextLeft.dD(vz);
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
			ptIns=bmNextRight.ptCen()+vx*bmNextRight.dD(vx)*.5+vy*bmNextRight.dL()*.5;
			dRotationAngle=360-dAngle;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmNextRight.dD(vx);
			dBeamHeight=bmNextRight.dD(vz);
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
			ptIns=bmNextRight.ptCen()+vx*bmNextRight.dD(vx)*.5-vy*bmNextRight.dL()*.5;
			dRotationAngle=dAngle;
			vecNewBeamX=vx.rotateBy(dRotationAngle, vz);
			vecNewBeamY=vy.rotateBy(dRotationAngle, vz);
			dBeamWidth=bmNextRight.dD(vx);
			dBeamHeight=bmNextRight.dD(vz);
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
