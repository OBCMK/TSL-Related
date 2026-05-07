#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
30.06.2008  -  version 1.0


Doel:
Deze TSL wordt gekoppeld aan een viewport. Als er in het element dat in de viewport staat een hoek, anders dan 90º, is ten opzichte van de verticale lijn,
wordt dit getoond.
De TSL plaatst ook een doorsnede tekening als één van de buitenkanten van het element schuin is afgesneden.
In deze doorsnede tekening wordt de afstand tussen buiten en binnenplaat en de hoek weergegeven.
 
Variabelen in OPM:
-. Geen

Werking
De TSL wordt in de template geplaatst, en aan een viewport gekoppeld. Voor het plaatsen van de TSL moet er een viewport geselecteerd worden.











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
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
* Revised: Anno Sportel 040729
* Change:  First revision
*
* Revised: Anno Sportel 050113
* Change:  First revision
*
* Revised: Anno Sportel 050513
* Change: Correct angles
*
* Revised: Anno Sportel 060216
* Change: Increase precision of calculation of angle.
*
* modified by Anno Sportel
* date: 30.06.2008
* version 1.0: 	Update for MultiElements
*
*/

Unit(1,"mm");

//Used to set the dimensioning layout.
PropString sDimLayout(0,_DimStyles,T("Dimension layout"));

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);
  showDialog();
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

Beam arBmTmp[] = el.beam();
Sheet arShTmp[] = el.sheet();

String sElNumber = el.number();
CoordSys csPreTransformation;
Element elPreTransformation = el;
if( sElNumber.token(0, "-") == "ME" ){
	TslInst arTsl[] = el.tslInst();
	Element arSubElements[0];
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
		
		if( tsl.scriptName() == "UN_Cmb-MultiElement" ){
			Entity arEnt[] = tsl.entity();
			for( int j=0;j<arEnt.length();j++ ){
				Entity ent = arEnt[j];
				Element elSub = (Element)ent;
				if( elSub.bIsValid() ){
					arSubElements.append(elSub);
					if( arSubElements.length() == 1 ){
						csEl = elSub.coordSys();
						elPreTransformation = elSub;
						
						arBmTmp.setLength(0);
						arShTmp.setLength(0);
					}
					arBmTmp.append(elSub.beam());
					arShTmp.append(elSub.sheet());
				}
			}
		}
	}
}
csPreTransformation.setToAlignCoordSys(
	elPreTransformation.ptOrg(), 
	elPreTransformation.vecX(), elPreTransformation.vecY(), elPreTransformation.vecZ(), 
	el.ptOrg(), 
	el.vecX(), el.vecY(), el.vecZ()
);
csPreTransformation.transformBy(ms2ps);

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Vector3d vxps = vx; vxps.transformBy(csPreTransformation);
Vector3d vyps = vy; vyps.transformBy(csPreTransformation);
Vector3d vzps = vz; vzps.transformBy(csPreTransformation);

Sheet arSh[0];
Sheet sh6[0];
Sheet sh1[0];
for( int i=0;i<arShTmp.length();i++ ){
	Sheet sh = arShTmp[i];
	arSh.append(sh);
	if( sh.myZoneIndex() == -1 ){
		sh6.append(sh);
	}
	if( sh.myZoneIndex() == 1 ){
		sh1.append(sh);
	}
}
if(sh6.length() == 0) return;
Sheet shInside = sh6[0];
if(sh1.length() == 0) return;
Sheet shOutside = sh1[0];

//DEBUG
if(_bOnDebug){
  for(int i=0; i<arSh.length(); i++){
    if(arSh[i].myZoneIndex() > 1 || arSh[i].myZoneIndex() < -1)continue;
    Display dpDebug(-1);
    dpDebug.color(arSh[i].color());
    Body bd(arSh[i].realBody());
    bd.transformBy(csPreTransformation);
    dpDebug.draw(bd);
  }
}

for(int i=0; i<arSh.length(); i++){
  if( arSh[i].myZoneIndex() == 1 || arSh[i].myZoneIndex() == -1){
    PLine pLine(arSh[i].plEnvelope());
    Point3d ptSh[] = pLine.vertexPoints(FALSE);
    for(int j=0; j<(ptSh.length()-1); j++){
Point3d p1 = ptSh[j];
p1.transformBy(csPreTransformation);p1.vis(1);
Point3d p2 = ptSh[j+1];
p2.transformBy(csPreTransformation);p2.vis(3);
      int nPtMiddleUpdated = FALSE;
      Vector3d vLine = ptSh[j] - ptSh[j+1];
      vLine.normalize();
      Vector3d vPerp = vz.crossProduct(vLine);
      vPerp.normalize();
      
      double dVpX = vx.dotProduct(vPerp);
      double dLineX = vx.dotProduct(vLine);
      double dLineL = U(300);
      double dText = U(350);

      Point3d ptMiddle = ptSh[j+1] + vLine * 0.5* vLine.dotProduct(ptSh[j] - ptSh[j+1]);
      if(arSh[i].myZoneIndex() == 1 && !nPtMiddleUpdated){
        nPtMiddleUpdated = TRUE;
        ptMiddle = ptMiddle + el.vecZ() * el.zone(1).dH();
      }
      if(dVpX > 0.99999 && dVpX < 1.00001){
        //Right
      }
      else if(dVpX < -0.99998 && dVpX > -1.00001){
        //Left
      }
      else if(dVpX > -0.00001 && dVpX < 0.00001){
        if( vLine.isCodirectionalTo(vxps) ){
          //Top
        }
        else{
          //Bottom
        }
      }
      else if(dVpX > 0 && dVpX < 1){
        if(dLineX > 0 && arSh[i].myZoneIndex() == 1){
          //Right - Top
          double dTransform = el.zone(1).dH();
          for(int k=0;k<ptSh.length();k++){
 //           ptSh[k] = ptSh[k] + el.vecZ() * dTransform;
          }
          //Dim lines
          PLine pl1(ptSh[j], ptSh[j] + vy * dLineL);
          pl1.transformBy(csPreTransformation);
          PLine plArc1(vz);
          plArc1.addVertex(ptSh[j] + vy * dLineL);
          plArc1.addVertex(ptSh[j] - vLine * dLineL, dLineL, _kCCWise);
          plArc1.transformBy(csPreTransformation);
          PLine plDim11(ptSh[j] + vy * (dLineL - U(50)), ptSh[j] + vy * (dLineL + U(50)));
          plDim11.transformBy(csPreTransformation);
          PLine plDim12(ptSh[j] - vLine * (dLineL - U(50)), ptSh[j] - vLine * (dLineL + U(50)));
          plDim12.transformBy(csPreTransformation);
          //Dim text
          double dAng1 = vy.angleTo(-vLine);
          String sAng1 = int(dAng1+U(0.5)) + "°";
          Vector3d vText1 = vy.rotateBy(0.5 * dAng1,vz);
          Point3d ptText1 = ptSh[j] + vText1 * (dText - U(100));
          vText1.transformBy(csPreTransformation);
          ptText1.transformBy(csPreTransformation);

          PLine pl2(ptSh[j+1], ptSh[j+1] + vx * dLineL);
          pl2.transformBy(csPreTransformation);
          PLine plArc2(vz);
          plArc2.addVertex(ptSh[j+1] + vx * dLineL);
          plArc2.addVertex(ptSh[j+1] + vLine * dLineL, dLineL, _kCWise);
          plArc2.transformBy(csPreTransformation);
          PLine plDim21(ptSh[j+1] + vx * (dLineL - U(50)), ptSh[j+1] + vx * (dLineL + U(50)));
          plDim21.transformBy(csPreTransformation);
          PLine plDim22(ptSh[j+1] + vLine * (dLineL - U(50)), ptSh[j+1] + vLine * (dLineL + U(50)));
          plDim22.transformBy(csPreTransformation);
          //Dim text
          double dAng2 = vx.angleTo(vLine);
          String sAng2 = int(dAng2 + U(0.5)) + "°";
          Vector3d vText2 = vx.rotateBy(-0.5 * dAng2,vz);
          Point3d ptText2 = ptSh[j+1] + vText2 * dText;
          vText2.transformBy(csPreTransformation);
          ptText2.transformBy(csPreTransformation);

          //draw polylines
          dp.color(1);//red
          dp.draw(pl1);
          dp.draw(pl2);
          dp.draw(plArc1);
          dp.draw(plArc2);
          dp.color(7);
          dp.draw(sAng1, ptText1, vText1.crossProduct(vzps), -vText1, 0, 0);
          dp.draw(sAng2, ptText2, vText2.crossProduct(-vzps), vText2, 0, 0);
          dp.color(6);//magenta
          dp.draw(plDim11);
          dp.draw(plDim12);
          dp.draw(plDim21);
          dp.draw(plDim22);

          //Draw section
          PLine plShInside = shInside.plEnvelope();
          Point3d ptInside = plShInside.closestPointTo(ptMiddle);
          plShInside.projectPointsToPlane(Plane(ptInside + el.vecZ() * el.zone(-1).dH(),el.vecZ()) ,el.vecZ());
          ptInside = plShInside.closestPointTo(ptMiddle);
Point3d _ptInside = ptInside;_ptInside.transformBy(csPreTransformation);_ptInside.vis(7);
Point3d _ptMiddle = ptMiddle;_ptMiddle.transformBy(csPreTransformation);_ptMiddle.vis(4);
          double dAngle = el.vecZ().angleTo(ptMiddle - ptInside);
          double dHeight = el.zone(-1).dH() + el.zone(0).dH() + el.zone(1).dH();
          double dDist = dHeight * tan(dAngle);
          Point3d p1 = ptMiddle - vLine * 0.5 * dHeight + vPerp * dLineL;
          Point3d p2 = p1 + vPerp * (dLineL + dDist);
          Point3d p3 = p2 + vLine * dHeight - vPerp * dDist;
          Point3d p4 = p3 - vPerp * dLineL;
          PLine plSection(p1,p2,p3,p4);
          plSection.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plSection);
 
          //draw text at section
          Point3d pText1 = p3 - vPerp * U(50);
          Point3d pText2 = pText1 - vLine * dHeight;
          pText1.transformBy(csPreTransformation);
          pText2.transformBy(csPreTransformation);
          Vector3d vText = vPerp;
          vText.transformBy(csPreTransformation);
          Vector3d vTextUp = vLine;
          vTextUp.transformBy(csPreTransformation);
          dp.color(7);
          dp.draw(T("Inner plate"),pText1,vText, vTextUp, -1,1);
          dp.draw(T("Outer plate"),pText2,vText, vTextUp, -1,-1);
 
          //dim
          Point3d ptDim[] = {p2, p3};
          DimLine dimLine(p3 - vLine * 2 * dHeight, vPerp, vLine);
          Dim dim(dimLine, ptDim, "<>", "<>", _kDimDelta);
          dim.transformBy(csPreTransformation);
          dp.color(6);
          dp.draw(dim);
          
          //Arc + extension lines
          Vector3d vSection(p3 - p2);
          vSection.normalize();
          //Angle
          double dAngSection = vSection.angleTo(vLine);
          PLine plArcSection(vz);
          plArcSection.addVertex(p2 + vLine * dLineL);
          plArcSection.addVertex(p2 + vSection * dLineL, 2 * dHeight, _kCWise);
          plArcSection.transformBy(csPreTransformation);
          PLine plSec1(p2 + vLine * (dLineL + U(50)), p2 + vLine * (dLineL - U(50)));
          PLine plSec2(p2 + vSection * (dLineL + U(50)), p2 + vSection * (dLineL - U(50)));
          plSec1.transformBy(csPreTransformation);
          plSec2.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plArcSection);
          dp.draw(plSec1);
          dp.draw(plSec2);
          
          //degrees
          Vector3d vTextSec = vSection.rotateBy(0.5 * dAngSection, vz);
          String sAngSec = int(dAngSection + U(0.5)) + "°";
          Point3d ptTextSec = p2 + vTextSec * dText;
          ptTextSec.transformBy(csPreTransformation);
          vTextSec.transformBy(csPreTransformation); 
          dp.color(7);
          dp.draw(sAngSec, ptTextSec, vTextSec.crossProduct(-vzps), vTextSec, 0, 0); 
        }
        else if(dLineX < 0 && arSh[i].myZoneIndex() == -1){
          //Right - Bottom
          double dTransform = el.zone(-1).dH();
          for(int k=0;k<ptSh.length();k++){
//            ptSh[k] = ptSh[k] - el.vecZ() * dTransform;
          }
          //Dim lines
          PLine pl1(ptSh[j], ptSh[j] + vx * dLineL);
          pl1.transformBy(csPreTransformation);
          PLine plArc1(vz);
          plArc1.addVertex(ptSh[j] + vx * dLineL);
          plArc1.addVertex(ptSh[j] - vLine * dLineL, dLineL, _kCCWise);
          plArc1.transformBy(csPreTransformation);
          PLine plDim11(ptSh[j] + vx * (dLineL - U(50)), ptSh[j] + vx * (dLineL + U(50)));
          plDim11.transformBy(csPreTransformation);
          PLine plDim12(ptSh[j] - vLine * (dLineL - U(50)), ptSh[j] - vLine * (dLineL + U(50)));
          plDim12.transformBy(csPreTransformation);
          //Dim text
          double dAng1 = vx.angleTo(-vLine);
          String sAng1 = int(dAng1 + U(0.5)) + "°";
          Vector3d vText1 = vx.rotateBy(0.5 * dAng1,vz);
          Point3d ptText1 = ptSh[j] + vText1 * dText;
          vText1.transformBy(csPreTransformation);
          ptText1.transformBy(csPreTransformation);

          PLine pl2(ptSh[j+1], ptSh[j+1] - vy * dLineL);
          pl2.transformBy(csPreTransformation);
          PLine plArc2(vz);
          plArc2.addVertex(ptSh[j+1] - vy * dLineL);
          plArc2.addVertex(ptSh[j+1] + vLine * dLineL, dLineL, _kCWise);
          plArc2.transformBy(csPreTransformation);
          PLine plDim21(ptSh[j+1] - vy * (dLineL - U(50)), ptSh[j+1] - vy * (dLineL + U(50)));
          plDim21.transformBy(csPreTransformation);
          PLine plDim22(ptSh[j+1] + vLine * (dLineL - U(50)), ptSh[j+1] + vLine * (dLineL + U(50)));
          plDim22.transformBy(csPreTransformation);
          //Dim text
          double dAng2 = (-vy).angleTo(vLine);
          String sAng2 = int(dAng2 + U(0.5)) + "°";
          Vector3d vText2 = (-vy).rotateBy(-0.5 * dAng2,vz);
          Point3d ptText2 = ptSh[j+1] + vText2 * (dText - U(100));
          vText2.transformBy(csPreTransformation);
          ptText2.transformBy(csPreTransformation);

          //draw polylines
          dp.color(1);//red
          dp.draw(pl1);
          dp.draw(pl2);
          dp.draw(plArc1);
          dp.draw(plArc2);
          dp.color(7);
          dp.draw(sAng1, ptText1, vText1.crossProduct(-vzps), vText1, 0, 0);
          dp.draw(sAng2, ptText2, vText2.crossProduct(vzps), -vText2, 0, 0);
          dp.color(6);//magenta
          dp.draw(plDim11);
          dp.draw(plDim12);
          dp.draw(plDim21);
          dp.draw(plDim22);

          //Draw section
          PLine plShOutside = shOutside.plEnvelope();
          Point3d ptOutside = plShOutside.closestPointTo(ptMiddle);
//          plShOutside.projectPointsToPlane(Plane(ptOutside + el.vecZ() * el.zone(1).dH(),el.vecZ()) ,el.vecZ());
//          ptOutside = plShOutside.closestPointTo(ptMiddle);
Point3d _ptOutside = ptOutside;_ptOutside.transformBy(csPreTransformation);_ptOutside.vis(2);
Point3d _ptMiddle = ptMiddle;_ptMiddle.transformBy(csPreTransformation);_ptMiddle.vis(4);
          double dAngle = el.vecZ().angleTo(ptOutside - ptMiddle);
          double dHeight = el.zone(-1).dH() + el.zone(0).dH() + el.zone(1).dH();
          double dDist = dHeight * tan(dAngle);
          Point3d p1 = ptMiddle - vLine * 0.5 * dHeight + vPerp * dLineL;
          Point3d p2 = p1 + vPerp * dLineL;
          Point3d p3 = p2 + vLine * dHeight + vPerp * dDist;
          Point3d p4 = p3 - vPerp * (dLineL + dDist);
          PLine plSection(p1,p2,p3,p4);
          plSection.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plSection);
 
          //draw text at section
          Point3d pText1 = p3 - vPerp * (dDist + U(50));
          Point3d pText2 = pText1 - vLine * dHeight;
          pText1.transformBy(csPreTransformation);
          pText2.transformBy(csPreTransformation);
          Vector3d vText = vPerp;
          vText = vPerp;
          vText.transformBy(csPreTransformation);
          Vector3d vTextUp;
          vTextUp = vLine;
          vTextUp.transformBy(csPreTransformation);
          dp.color(7);
          dp.draw(T("Inner plate"),pText1, -vText, -vTextUp, 1,-1);
          dp.draw(T("Outer plate"),pText2, -vText, -vTextUp, 1,1);
 
          //dim
          Point3d ptDim[] = {p2, p3};
          DimLine dimLine(p2 + vLine * 2 * dHeight, -vPerp, -vLine);
          Dim dim(dimLine, ptDim, "<>", "<>", _kDimDelta);
          dim.transformBy(csPreTransformation);
          dp.color(6);
          dp.draw(dim);
          
          //Arc + extension lines
          Vector3d vSection(p3 - p2);
          vSection.normalize();
          //Angle
          double dAngSection = vSection.angleTo(vLine);
          PLine plArcSection(vz);
          plArcSection.addVertex(p3 - vLine * (dHeight + dLineL));
          plArcSection.addVertex(p3 - vSection * (dHeight + dLineL), 2 * dHeight, _kCCWise);
          plArcSection.transformBy(csPreTransformation);
          PLine plSec1(p3 - vLine * (dHeight + dLineL + U(50)), p3 - vLine * (dHeight + dLineL - U(50)));
          PLine plSec2(p3 - vSection * (dHeight + dLineL + U(50)), p3 - vSection * (dHeight + dLineL - U(50)));
          plSec1.transformBy(csPreTransformation);
          plSec2.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plArcSection);
          dp.draw(plSec1);
          dp.draw(plSec2);
          
          //degrees
          Vector3d vTextSec = vSection.rotateBy(-0.5 * dAngSection, vz);
          String sAngSec = int(dAngSection + U(0.5)) + "°";
          Point3d ptTextSec = p3 - vTextSec * (dHeight + dText);
          ptTextSec.transformBy(csPreTransformation);
          vTextSec.transformBy(csPreTransformation); 
          dp.color(7);
          dp.draw(sAngSec, ptTextSec, vTextSec.crossProduct(vzps), -vTextSec, 0, 0); 
        }
      }
      else if(dVpX < 0 && dVpX > -1){
        if(dLineX > 0 && arSh[i].myZoneIndex() == 1){
          //Left - Top
          double dTransform = el.zone(1).dH();
          for(int k=0;k<ptSh.length();k++){
//            ptSh[k] = ptSh[k] + el.vecZ() * dTransform;
          }
          //Dim lines
          PLine pl1(ptSh[j], ptSh[j] - vx * dLineL);
          pl1.transformBy(csPreTransformation);

          PLine plArc1(vz);
          plArc1.addVertex(ptSh[j] - vx * dLineL);
          plArc1.addVertex(ptSh[j] - vLine * dLineL, dLineL, _kCCWise);
          plArc1.transformBy(csPreTransformation);
          PLine plDim11(ptSh[j] - vx * (dLineL - U(50)), ptSh[j] - vx * (dLineL + U(50)));
          plDim11.transformBy(csPreTransformation);
          PLine plDim12(ptSh[j] - vLine * (dLineL - U(50)), ptSh[j] - vLine * (dLineL + U(50)));
          plDim12.transformBy(csPreTransformation);
          //Dim text
          double dAng1 = (-vx).angleTo(-vLine);
          String sAng1 = int(dAng1 + U(0.5)) + "°";
          Vector3d vText1 = (-vx).rotateBy(0.5 * dAng1,vz);
          Point3d ptText1 = ptSh[j] + vText1 * (dText - U(100));
          vText1.transformBy(csPreTransformation);
          ptText1.transformBy(csPreTransformation);

          PLine pl2(ptSh[j+1], ptSh[j+1] + vy * dLineL);
          pl2.transformBy(csPreTransformation);
          PLine plArc2(vz);
          plArc2.addVertex(ptSh[j+1] + vy * dLineL);
          plArc2.addVertex(ptSh[j+1] + vLine * dLineL, dLineL, _kCWise);
          plArc2.transformBy(csPreTransformation);
          PLine plDim21(ptSh[j+1] + vy * (dLineL - U(50)), ptSh[j+1] + vy * (dLineL + U(50)));
          plDim21.transformBy(csPreTransformation);
          PLine plDim22(ptSh[j+1] + vLine * (dLineL - U(50)), ptSh[j+1] + vLine * (dLineL + U(50)));
          plDim22.transformBy(csPreTransformation);
          //Dim text
          double dAng2 = vy.angleTo(vLine);
          String sAng2 = int(dAng2 + U(0.5)) + "°";
          Vector3d vText2 = vy.rotateBy(-0.5 * dAng2,vz);
          Point3d ptText2 = ptSh[j+1] + vText2 * dText;
          vText2.transformBy(csPreTransformation); 
          ptText2.transformBy(csPreTransformation);

          //draw polylines
          dp.color(1);//red
          dp.draw(pl1);
          dp.draw(pl2);
          dp.draw(plArc1);
          dp.draw(plArc2);
          dp.color(7);
          dp.draw(sAng1, ptText1, vText1.crossProduct(vzps), -vText1, 0, 0);
          dp.draw(sAng2, ptText2, vText2.crossProduct(-vzps), vText2, 0, 0);
          dp.color(6);//magenta
          dp.draw(plDim11);
          dp.draw(plDim12);
          dp.draw(plDim21);
          dp.draw(plDim22);

          //Draw section
          PLine plShInside = shInside.plEnvelope();
          Point3d ptInside = plShInside.closestPointTo(ptMiddle);
          plShInside.projectPointsToPlane(Plane(ptInside + el.vecZ() * el.zone(-1).dH(),el.vecZ()) ,el.vecZ());
          ptInside = plShInside.closestPointTo(ptMiddle);
Point3d _ptInside = ptInside;_ptInside.transformBy(csPreTransformation);_ptInside.vis(3);
Point3d _ptMiddle = ptMiddle;_ptMiddle.transformBy(csPreTransformation);_ptMiddle.vis(4);
          double dAngle = el.vecZ().angleTo(ptMiddle - ptInside);
          double dHeight = el.zone(-1).dH() + el.zone(0).dH() + el.zone(1).dH();
          double dDist = dHeight * tan(dAngle);
          Point3d p1 = ptMiddle - vLine * 0.5 * dHeight + vPerp * dLineL;
          Point3d p2 = p1 + vPerp * (dLineL + dDist);
          Point3d p3 = p2 + vLine * dHeight - vPerp * dDist;
          Point3d p4 = p3 - vPerp * dLineL;
          PLine plSection(p1,p2,p3,p4);
          plSection.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plSection);
 
          //draw text at section
          Point3d pText1 = p3 - vPerp * U(50);
          Point3d pText2 = pText1 - vLine * dHeight;
          pText1.transformBy(csPreTransformation);
          pText2.transformBy(csPreTransformation);
          Vector3d vText = vPerp;
          vText = vPerp;
          vText.transformBy(csPreTransformation);
          Vector3d vTextUp;
          vTextUp = vLine;
          vTextUp.transformBy(csPreTransformation);
          dp.color(7);
          dp.draw(T("Inner plate"),pText1,vText, vTextUp, -1,1);
          dp.draw(T("Outer plate"),pText2,vText, vTextUp, -1,-1);
 
          //dim
          Point3d ptDim[] = {p2, p3};
          DimLine dimLine(p3 - vLine * 2 * dHeight, vPerp, vLine);
          Dim dim(dimLine, ptDim, "<>", "<>", _kDimDelta);
          dim.transformBy(csPreTransformation);
          dp.color(6);
          dp.draw(dim);
          
          //Arc + extension lines
          Vector3d vSection(p3 - p2);
          vSection.normalize();
          //Angle
          double dAngSection = vSection.angleTo(vLine);
          PLine plArcSection(vz);
          plArcSection.addVertex(p2 + vLine * (dHeight + dLineL));
          plArcSection.addVertex(p2 + vSection * (dHeight + dLineL), 2 * dHeight, _kCWise);
          plArcSection.transformBy(csPreTransformation);
          PLine plSec1(p2 + vLine * (dHeight + dLineL + U(50)), p2 + vLine * (dHeight + dLineL - U(50)));
          PLine plSec2(p2 + vSection * (dHeight + dLineL + U(50)), p2 + vSection * (dHeight + dLineL - U(50)));
          plSec1.transformBy(csPreTransformation);
          plSec2.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plArcSection);
          dp.draw(plSec1);
          dp.draw(plSec2);
          
          //degrees
          Vector3d vTextSec = vSection.rotateBy(0.5 * dAngSection, vz);
          String sAngSec = int(dAngSection + U(0.5)) + "°";
          Point3d ptTextSec = p2 + vTextSec * (dHeight + dText);
          ptTextSec.transformBy(csPreTransformation);
          vTextSec.transformBy(csPreTransformation); 
          dp.color(7);
          dp.draw(sAngSec, ptTextSec, vTextSec.crossProduct(-vzps), vTextSec, 0, 0); 
        }
        else if(dLineX < 0 && arSh[i].myZoneIndex() == -1){
          //Left - Bottom
          double dTransform = el.zone(-1).dH();
          for(int k=0;k<ptSh.length();k++){
//            ptSh[k] = ptSh[k] - el.vecZ() * dTransform;
          }
          //Dim lines
          PLine pl1(ptSh[j], ptSh[j] - vy * dLineL);
          pl1.transformBy(csPreTransformation);
          PLine plArc1(vz);
          plArc1.addVertex(ptSh[j] - vy * dLineL);
          plArc1.addVertex(ptSh[j] - vLine * dLineL, dLineL, _kCCWise);
          plArc1.transformBy(csPreTransformation);
          PLine plDim11(ptSh[j] - vy * (dLineL - U(50)), ptSh[j] - vy * (dLineL + U(50)));
          plDim11.transformBy(csPreTransformation);
          PLine plDim12(ptSh[j] - vLine * (dLineL - U(50)), ptSh[j] - vLine * (dLineL + U(50)));
          plDim12.transformBy(csPreTransformation);
          //Dim text
          double dAng1 = (-vy).angleTo(-vLine);
          String sAng1 = int(dAng1 + U(0.5)) + "°";
          Vector3d vText1 = (-vy).rotateBy(0.5 * dAng1,vz);
          Point3d ptText1 = ptSh[j] + vText1 * dText;
          vText1.transformBy(csPreTransformation);
          ptText1.transformBy(csPreTransformation);

          PLine pl2(ptSh[j+1], ptSh[j+1] - vx * dLineL);
          pl2.transformBy(csPreTransformation);
          PLine plArc2(vz);
          plArc2.addVertex(ptSh[j+1] - vx * dLineL);
          plArc2.addVertex(ptSh[j+1] + vLine * dLineL, dLineL, _kCWise);
          plArc2.transformBy(csPreTransformation);
          PLine plDim21(ptSh[j+1] - vx * (dLineL - U(50)), ptSh[j+1] - vx * (dLineL + U(50)));
          plDim21.transformBy(csPreTransformation);
          PLine plDim22(ptSh[j+1] + vLine * (dLineL - U(50)), ptSh[j+1] + vLine * (dLineL + U(50)));
          plDim22.transformBy(csPreTransformation);
          //Dim text
          double dAng2 = (-vx).angleTo(vLine);
          String sAng2 = int(dAng2 + U(0.5)) + "°";
          Vector3d vText2 = (-vx).rotateBy(-0.5 * dAng2,vz);
          Point3d ptText2 = ptSh[j+1] + vText2 * (dText - U(100));
          vText2.transformBy(csPreTransformation);
          ptText2.transformBy(csPreTransformation);

          //draw polylines
          dp.color(1);//red
          dp.draw(pl1);
          dp.draw(pl2);
          dp.draw(plArc1);
          dp.draw(plArc2);
          dp.color(7);
          dp.draw(sAng1, ptText1, -vText1.crossProduct(vzps), vText1, 0, 0);
          dp.draw(sAng2, ptText2, vText2.crossProduct(vzps), -vText2, 0, 0);
          dp.color(6);//magenta
          dp.draw(plDim11);
          dp.draw(plDim12);
          dp.draw(plDim21);
          dp.draw(plDim22);

          //Draw section
          PLine plShOutside = shOutside.plEnvelope();
          Point3d ptOutside = plShOutside.closestPointTo(ptMiddle);
//          plShOutside.projectPointsToPlane(Plane(ptOutside + el.vecZ() * el.zone(1).dH(),el.vecZ()) ,el.vecZ());
//          ptOutside = plShOutside.closestPointTo(ptMiddle);
Point3d _ptOutside = ptOutside;_ptOutside.transformBy(csPreTransformation);_ptOutside.vis(5);
Point3d _ptMiddle = ptMiddle;_ptMiddle.transformBy(csPreTransformation);_ptMiddle.vis(4);
          double dAngle = el.vecZ().angleTo(ptOutside - ptMiddle);
          double dHeight = el.zone(-1).dH() + el.zone(0).dH() + el.zone(1).dH();
          double dDist = dHeight * tan(dAngle);
          Point3d p1 = ptMiddle - vLine * 0.5 * dHeight + vPerp * dLineL;
          Point3d p2 = p1 + vPerp * (dLineL + dDist);
          Point3d p3 = p2 + vLine * dHeight - vPerp * dDist;
          Point3d p4 = p3 - vPerp * dLineL;
          PLine plSection(p1,p2,p3,p4);
          plSection.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plSection);
 
          //draw text at section
          Point3d pText1 = p2 - vPerp * (dDist + U(50));
          Point3d pText2 = pText1 + vLine * dHeight;
          pText1.transformBy(csPreTransformation);
          pText2.transformBy(csPreTransformation);
          Vector3d vText = vPerp;
          vText = vPerp;
          vText.transformBy(csPreTransformation);
          Vector3d vTextUp;
          vTextUp = vLine;
          vTextUp.transformBy(csPreTransformation);
          dp.color(7);
          dp.draw(T("Inner plate"),pText1,-vText, -vTextUp, 1,1);
          dp.draw(T("Outer plate"),pText2,-vText, -vTextUp, 1,-1);
 
          //dim
          Point3d ptDim[] = {p2, p3};
          DimLine dimLine(p2 - vLine * 2 * dHeight, -vPerp, -vLine);
          Dim dim(dimLine, ptDim, "<>", "<>", _kDimDelta);
          dim.transformBy(csPreTransformation);
          dp.color(6);
          dp.draw(dim);
          
          //Arc + extension lines
          Vector3d vSection(p3 - p2);
          vSection.normalize();
          //Angle
          double dAngSection = vSection.angleTo(vLine);
          PLine plArcSection(vz);
          plArcSection.addVertex(p2 + vLine * (dHeight + dLineL));
          plArcSection.addVertex(p2 + vSection * (dHeight + dLineL), 2 * dHeight, _kCWise);
          plArcSection.transformBy(csPreTransformation);
          PLine plSec1(p2 + vLine * (dHeight + dLineL + U(50)), p2 + vLine * (dHeight + dLineL - U(50)));
          PLine plSec2(p2 + vSection * (dHeight + dLineL + U(50)), p2 + vSection * (dHeight + dLineL - U(50)));
          plSec1.transformBy(csPreTransformation);
          plSec2.transformBy(csPreTransformation);
          dp.color(1);
          dp.draw(plArcSection);
          dp.draw(plSec1);
          dp.draw(plSec2);
          
          //degrees
          Vector3d vTextSec = vSection.rotateBy(0.5 * dAngSection, vz);
          String sAngSec = int(dAngSection + U(0.5)) + "°";
          Point3d ptTextSec = p2 + vTextSec * (dHeight + dText - U(100));
          ptTextSec.transformBy(csPreTransformation);
          vTextSec.transformBy(csPreTransformation); 
          dp.color(7);
          dp.draw(sAngSec, ptTextSec, vTextSec.crossProduct(vzps), -vTextSec, 0, 0); 
        }
      }
    }
  }
  else{
    continue;
  }
}














#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`A)'0$_2F-#=YSC8V?P_QHMYCMY_F+N/\`<;]/\:3%9=_S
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
B`!0`4`%`!0`4`%`!0`4`%`!0!+;]'_WOZ"HGT&35``#_V5`!
`











#End
