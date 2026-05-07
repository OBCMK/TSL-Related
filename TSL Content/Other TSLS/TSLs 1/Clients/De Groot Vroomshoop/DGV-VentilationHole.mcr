#Version 7
#BeginDescription
Adds ventilation holes in stick framing walls. Width&height sizes of hole, and heigth from floor to hole can be set by user.
v: 1.0: dr@hsb-cad.com




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*	Author: David Rueda (dr@hsb-cad.com)
  	Date: 18-Oct-2006
*/

U(25,1);

//Props
PropDouble dWidth(0,U(170),T("Width"));
PropDouble dHeight(1,U(50),T("Height"));
PropDouble dElHeight(2,U(1800),T("Height in element"));
if( _Map.hasDouble("HEIGHT IN ELEMENT") ){
	dElHeight.set(_Map.getDouble("HEIGHT IN ELEMENT"));
	_Map.removeAt("HEIGHT IN ELEMENT", TRUE);
}
PropInt nZoneIndex(3,1,T("Zone index")); 
PropInt nToolingIndex(4,0,T("Tooling index"));

// bOnInsert
if(_bOnInsert){
	
	showDialog();            
        
	_Element.append(getElement(T("Select wall element")));
        _PtG.append(getPoint(T("Select insertion point(s)")));
        
	//Extra points selection (Optional)
	Point3d ptLast = _PtG[0];
        while (1){
		PrPoint ssP2("\n" + T("Select next point") + " " + T("(optional)"),ptLast); 
	        if (ssP2.go()==_kOk){
		ptLast = ssP2.value(); // retrieve the selected point
		_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		}
		else
			break;
            }// do while

	return;
}

if(_Element.length()==0){
	reportMessage("\n"+T("No element selected)"));
	return;
}

//if(_PtG.length()==0){
//	reportMessage("\n"+T("No point selected)"));
//	return;
//}

//Get element and its vectors
Element el=_Element0;
CoordSys csEl=el.coordSys();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();

assignToElementGroup(el,TRUE, 0, 'T');

//Getting zone
ElemZone ez = _Element0.zone(nZoneIndex); 
Sheet sh[]=el.sheet(nZoneIndex);
  
Point3d ptAlignTo=el.ptOrg()+vy*dElHeight; //Selected points will realign vertically to this point
Point3d ptDrillStart; //Start point for circular drillings
Point3d ptDrillEnd; //End point for circular drillings

_Pt0 += vy*vy.dotProduct(ptAlignTo-_Pt0);
for(int i=0;i<_PtG.length();i++){
	//Realign points to set height along el.vecY()
	_PtG[i]+=vy*vy.dotProduct(ptAlignTo-_PtG[i]);
}


double dDrillDiameter;
Point3d arPtVent[0];
arPtVent.append(_Pt0);
arPtVent.append(_PtG);
for(int i=0;i<arPtVent.length();i++){

	//Realign points to ez.ptOrg() + a small offset (to avoid coplanary faces)
	arPtVent[i]+=vz*vz.dotProduct((ez.ptOrg()+vz*ez.dH()*1.5)-arPtVent[i]);

	//Create holes
	if(dWidth>=dHeight){
		ptDrillStart=arPtVent[i]-vx*(dWidth*.5-dHeight*.5);
		ptDrillEnd=ptDrillStart-vz*ez.dH()*2;
		dDrillDiameter=dHeight;
	}
	else{
		ptDrillStart=arPtVent[i]-vy*(dHeight*.5-dWidth*.5);
		ptDrillEnd=ptDrillStart-vz*ez.dH()*2;
		dDrillDiameter=dWidth;
	}
	
	Drill drill1 (ptDrillStart,ptDrillEnd,dDrillDiameter/2); 
	drill1.addMeToGenBeams(sh);

	if(dWidth>=dHeight){
		ptDrillStart=arPtVent[i]+vx*(dWidth*.5-dHeight*.5);
		ptDrillEnd=ptDrillStart-vz*ez.dH()*2;
		dDrillDiameter=dHeight;
	}
	else{
		ptDrillStart=arPtVent[i]+vy*(dHeight*.5-dWidth*.5);
		ptDrillEnd=ptDrillStart-vz*ez.dH()*2;
		dDrillDiameter=dWidth;
	}

	Drill drill2 (ptDrillStart,ptDrillEnd,dDrillDiameter/2); 
	drill2.addMeToGenBeams(sh);

	BeamCut bmct(arPtVent[i],-vx,-vy,-vz,dWidth-dHeight,dHeight,ez.dH()*2,0,0,1);
	bmct.addMeToGenBeamsIntersect(sh);

	//Display
	arPtVent[i]+=vz*vz.dotProduct(ez.ptOrg()-arPtVent[i]);
	PLine pl1(vz);
	pl1.addVertex(arPtVent[i]+vx*dWidth*.5);
	pl1.addVertex(arPtVent[i]-vx*dWidth*.5);
	pl1.addVertex(arPtVent[i]);
	pl1.addVertex(arPtVent[i]+vy*dHeight*.5);
	pl1.addVertex(arPtVent[i]-vy*dHeight*.5);
	Display ds(-1);
	ds.draw(pl1);			
}
















#End
#BeginThumbnail





#End
