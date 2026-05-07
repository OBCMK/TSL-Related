#Version 7
#BeginDescription
HSB-Mark-Beams places marks on places where two beams are touching each other. Head-to-head contacts are nog considerd.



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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2004 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 041015
* Change:  First revision
*
*/

Unit(1,"mm");

//Insert donde in script.
if(_bOnInsert){
  //Select an element
  _Element.append(getElement(T("Select an element")));
  //Return to drawing. _bOnInsert is set to FALSE
  return;
}

//Check if there are elements selected. If not erase instance and return to drawing.
if(_Element.length()==0){eraseInstance(); return;}

//Assign selected element to el.
Element el = _Element[0];
//place marble on origin of element. (only shown if no display is used in tsl)
_Pt0 = el.ptOrg();
//Create coordsys.
CoordSys csEl = el.coordSys();

//Get all beams from this element.
Beam arBm[] = el.beam();

//On debug only
//Display all beams of the element.
if(_bOnDebug){
  Display dp(32);
  for(int i=0; i<arBm.length(); i++){
    dp.draw(arBm[i].realBody());
  }
}

//Loop over all beams.
for(int i=0; i<arBm.length(); i++){
  //Define points on both sides of the beam
  Point3d ptBm1 = arBm[i].ptCen() - 0.5 * arBm[i].vecY() * arBm[i].dW();
  Point3d ptBm2 = arBm[i].ptCen() + 0.5 * arBm[i].vecY() * arBm[i].dW();
  //Define a line through those points in the vecX direction of this beam.
  Line lnBm1(ptBm1, arBm[i].vecX());
  Line lnBm2(ptBm2, arBm[i].vecX());

  //Filter all beams with a T-connection on this beam. dRange is 0.
  Beam arBmT[] = arBm[i].filterBeamsTConnection(arBm, 0.5 * arBm[i].dW(), TRUE);

  //Loop over all beams with a T-connection with male beam.
  for(int j=0; j<arBmT.length(); j++){
    //Eliminate head-to-head beams.
    if( arBmT[j].hasTConnection(arBm[i], 0.5 * arBm[i].dW(), TRUE) ) continue;

    //Vector in direction of centerpoint of male beam
    Vector3d vecNormalFace = arBmT[j].vecY();
    if( arBmT[j].vecY().dotProduct(arBm[i].ptCen() - arBmT[j].ptCen()) < 0 ){
      vecNormalFace = -arBmT[j].vecY();
    }
    //Point for plane to find intersection with lines.
    Point3d ptMarkPlane = arBmT[j].ptCen() + 0.5 * vecNormalFace * arBmT[j].dW();

    //Define points on beam with a T-connection
    //Find intersection points with lines and a plane
    if(lnBm1.vecX().isPerpendicularTo(arBmT[j].vecY())) return;
    Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
    if(lnBm2.vecX().isPerpendicularTo(arBmT[j].vecY())) return;
    Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
    ptMark1.vis();
    ptMark2.vis();
    //Define a Mark-tool which draws two lines on the female beam of the T-connection.
    Mark mark( ptMark1, ptMark2, vecNormalFace );
    //Add tool to the female beam of the T-connection.
    arBmT[j].addTool(mark);
  }
}


//change marble diameter
setMarbleDiameter(U(1));


#End
#BeginThumbnail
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
:1110`4444`%%%%`!1110`4444`%%%%`'_]D`
`
#End
