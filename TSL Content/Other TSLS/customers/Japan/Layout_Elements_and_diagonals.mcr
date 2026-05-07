#Version 7
#BeginDescription
Displays (or not) shapes of every element and it's diagonals in paper space

v 1.1: 26-Sep-06: (DR): Properties added:
- Multicolor
- Uniform color
v 1.0: 25-Sep-06: (DR)



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
U(1,"mm");

int na[]={1,2};

String sarrShowHide[] = {T("Show"), T("Hide")}; 
PropString sShow1(0, sarrShowHide, T("Diagonal 1")); 
PropString sShow2(1, sarrShowHide, T("Diagonal 2")); 
PropString sShowTriangle(2, sarrShowHide, T("Diagonal when element is triangle")); 
PropString sShowElement(3, sarrShowHide, T("Elements profile")); 
String sarrYesNo[]={T("Yes"),T("No")};
PropString sYesNo(4, sarrYesNo, T("Multicolor"),T("Yes"));
PropInt nOnlyColor(0,-1,T("Uniform color"));
nOnlyColor.setDescription(T("Only valid if Multicolor is set to NO"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	return;
}

//Check if there is a viewport selected
if (_Viewport.length()==0) return;
Viewport vp = _Viewport[0]; // take last element of array

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
Element el = vp.element();
CoordSys csEl = el.coordSys();

_Pt0=vp.ptCenPS()-_XW*vp.widthPS()*.5-_YW*vp.heightPS()*.5;
//Determine in which direction the element is shown in the viewport. Act accordingly.
Vector3d vx;
Vector3d vy;
Vector3d vz;
Vector3d vxTemp = csEl.vecX();
vxTemp.transformBy(ms2ps);
vxTemp.normalize();
Vector3d vyTemp = csEl.vecY();
vyTemp.transformBy(ms2ps);
vyTemp.normalize();
Vector3d vzTemp = csEl.vecZ();
vzTemp.transformBy(ms2ps);
vzTemp.normalize();
if( _XW.isParallelTo(vxTemp) ){
  vx = csEl.vecX();
  if( !_XW.isCodirectionalTo(vxTemp) ){
    vx = -csEl.vecX();
  }
  if( _YW.isParallelTo(vyTemp) ){
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecY();
  }
}
else if( _XW.isParallelTo(vyTemp) ){
  vx = csEl.vecY();
  if( !_XW.isCodirectionalTo(vyTemp) ){
    vx = -csEl.vecY();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecZ();
  }
  else{
    vy = csEl.vecZ();
    if( !_YW.isCodirectionalTo(vzTemp) ){
      vy = -csEl.vecZ();
    }
    vz = csEl.vecX();
  }
}
else if( _XW.isParallelTo(vzTemp) ){
  vx = csEl.vecZ();
  if( !_XW.isCodirectionalTo(vzTemp) ){
    vx = -csEl.vecZ();
  }
  if( _YW.isParallelTo(vxTemp) ){
    vy = csEl.vecX();
    if( !_YW.isCodirectionalTo(vxTemp) ){
      vy = -csEl.vecX();
    }
    vz = csEl.vecY();
  }
  else{
    vy = csEl.vecY();
    if( !_YW.isCodirectionalTo(vyTemp) ){
      vy = -csEl.vecY();
    }
    vz = csEl.vecX();
  }
}
else{
  //reportNotice("Error!\nVectors not aligned.");
  //return;
}
//Vectors are set.
Point3d ptElPtOrgPS = el.ptOrg();ptElPtOrgPS.transformBy(ms2ps);
Vector3d vxps = vx;vxps.transformBy(ms2ps);
Vector3d vyps = vy;vyps.transformBy(ms2ps);
Vector3d vzps = vz;vzps.transformBy(ms2ps);

//Getting all roof/floor elements
Group grAll=el.elementGroup();
String sGroup=grAll.namePart(0)+"\\"+grAll.namePart(1);
Group grFloor=Group(sGroup);
Entity ent[]=grFloor.collectEntities(true,ElementRoof(),_kAllSpaces);

int nColor=0;
for(int i=0;i<ent.length();i++){//Loop for every element
	Element el=(Element)ent[i];//Casting
	if(!el.bIsValid())
		continue;
	PLine plEl=el.plEnvelope(); 
	PLine plElPS=plEl;plElPS.transformBy(ms2ps);
	Display dspl(-1);
	if(nColor==2||nColor==4)
			nColor++;
	if(nColor>7)
		nColor=0;
	if(sYesNo==sarrYesNo[0])
		dspl.color(nColor);
	else
		dspl.color(nOnlyColor);
	if(sShowElement==sarrShowHide[0])
		dspl.draw(plElPS);
		
	//Drawing diagonals
	Point3d pts[]=plEl.vertexPoints(1);
	Point3d ptStart1,ptStart2,ptEnd1,ptEnd2;
	double dDistance1, dDistance2;
	PLine plDiag1, plDiag2;

	if(pts.length()>3){//If element is not a triangle
		for(int j=0; j<pts.length();j++){
			for(int k=0; k<pts.length();k++){
				if((pts[j]-pts[k]).length()>dDistance1
				&&k!=j
				&&(k-j)!=1
				&&(j-k)!=1)
				{
					dDistance1=(pts[j]-pts[k]).length();
					ptStart1=pts[j];
					ptEnd1=pts[k];
				}
					
			}
		}
	
		for(int j=0; j<pts.length();j++){
			for(int k=0; k<pts.length();k++){
				if((pts[j]-pts[k]).length()>dDistance2
				&&k!=j
				&&(k-j)!=1
				&&(j-k)!=1
				&&(ptStart1-pts[j]).length()>U(1)
				&&(ptStart1-pts[k]).length()>U(1)
				&&(ptEnd1-pts[j]).length()>U(1)
				&&(ptEnd1-pts[k]).length()>U(1))
				{
					dDistance2=(pts[j]-pts[k]).length();
					ptStart2=pts[j];
					ptEnd2=pts[k];
				}
					
			}
		}	
		
	//Drawing diagonals
	ptStart1.transformBy(ms2ps);	
	ptEnd1.transformBy(ms2ps);	
	ptStart2.transformBy(ms2ps);	
	ptEnd2.transformBy(ms2ps);	
	plDiag1.addVertex(ptStart1);
	plDiag1.addVertex(ptEnd1);
	if(sShow1==sarrShowHide[0])
		dspl.draw(plDiag1);
	plDiag2.addVertex(ptStart2);
	plDiag2.addVertex(ptEnd2);
	if(sShow2==sarrShowHide[0])
		dspl.draw(plDiag2);
	} 
	
	else{//If element is a triangle
		
		double dSide;
		PLine plSide1;
		for(int j=0; j<pts.length();j++){//Searching longest side
			for(int k=0; k<pts.length();k++){
				if(dSide<(pts[j]-pts[k]).length()){
					dSide=(pts[j]-pts[k]).length();
					ptStart1=pts[j];
					ptEnd1=pts[k];
					if(j==0){
						if(k==1)
							ptEnd2=pts[2];
						else if(k==2)
							ptEnd2=pts[1];
					}
					else if(j==1){
						if(k==0)
							ptEnd2=pts[2];
						else if(k==2)
							ptEnd2=pts[0];
					}
					else if(j==2){
						if(k==0)
							ptEnd2=pts[1];
						else if(k==1)
							ptEnd2=pts[0];
					}

				}
			}
		}
		
		plSide1.addVertex(ptStart1);
		plSide1.addVertex(ptEnd1);
		ptStart2=plSide1.ptMid();
		plDiag1.addVertex(ptStart2);
		plDiag1.addVertex(ptEnd2);
		plDiag1.transformBy(ms2ps);
		if(sShowTriangle==sarrShowHide[0])
			dspl.draw(plDiag1);		

		
	
	}
	nColor++;
}




#End
#BeginThumbnail





#End
