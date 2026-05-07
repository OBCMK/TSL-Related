#Version 7
#BeginDescription
mk:31-8-04: updated tsl to only show timbers that are set as subassemblies






















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents


String arHsbId[]={"94","78","18","114","12","130","24","81","82","131","133","79","80","30","87","89","95","99","138","76","74","96","75","73","95","32","139","140"};



if (_bOnInsert) {
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

Display dp(-1); // use color of entity for frame

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;
	
/////////////////////////

Element el = vp.element();

CoordSys csVp = _Viewport[0].coordSys();



  Beam arBeam[0]; 
  arBeam  = el.beam();

for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    int bOK = false;
    Beam bm = arBeam[i];


    int iHsbId = arHsbId.find(bm.name("hsbId"));	
TslInst subAss = bm.subAssembly();
if ( (iHsbId>-1) && (subAss.bIsValid())){
// the beam bm belongs to a subassembly


		Body bdBeam = bm.realBody();
		bdBeam.transformBy(csVp);
		dp.draw(bdBeam);

 

	}
}















#End
#BeginThumbnail


#End
