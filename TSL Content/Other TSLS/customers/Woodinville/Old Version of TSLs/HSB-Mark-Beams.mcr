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
    if(lnBm1.vecX().isPerpendicularTo(arBmT[j].vecY())) continue;
    Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
    if(lnBm2.vecX().isPerpendicularTo(arBmT[j].vecY())) continue;
    Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
    ptMark1.vis();
    ptMark2.vis();
    //Define a Mark-tool which draws two lines on the female beam of the T-connection.
    Mark mark( ptMark1, ptMark2, vecNormalFace );
    //Add tool to the female beam of the T-connection.
    arBmT[j].addTool(mark);
  }
}

//place marble on origin of element. (only shown if no display is used in tsl)
_Pt0 = el.ptOrg();

//change marble diameter
setMarbleDiameter(U(1));




#End
#BeginThumbnail

#End
