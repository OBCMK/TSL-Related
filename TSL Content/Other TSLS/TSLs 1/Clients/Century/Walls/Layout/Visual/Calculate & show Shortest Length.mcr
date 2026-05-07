#Version 7
#BeginDescription
Version 2.00--------15.12.2004---------kr@hsb-cad.com
New implementation of shortest length. Now look at the edges of the solid of the beam.
Version 1.03--------23-06-2004---------kr@hsb-cad.com
All vertical beams are taken.
Version 1.02--------28-05-2004---------as@hsb-cad.com
Rounding problem solved
Version 1.01--------28-05-2004---------as@hsb-cad.com
Calculate shortest length of beams. A double is converted to int.
This may couse some rounding problems. A round function on a double  is a something to be done by KR.
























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
Unit(1,"mm"); // script uses mm

int nDefault = _DimStyles.find("hsb-BOM",0);
PropString strDimStyle(0,_DimStyles,"Dim style",nDefault);

PropDouble propMoveFactorAlongBeam(0,3,"Move factor along beam axis");
PropDouble propMoveFactorPerpendicularToBeam(1,1,"Move factor perpendicular to beam axis");

if (_bOnInsert) {
  
   _Pt0 = getPoint("Select an arbitrary location for the TSL entity."); // select point
  Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
  _Viewport.append(vp);

  return;

}

Display dp(-1); // use color of entity for frame
dp.dimStyle(strDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

if (_bOnDebug) {
// draw the scriptname at insert point
dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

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

// arBeam = el.vecX().filterBeamsParallel(arBeam);

for (int i=0; i<arBeam.length(); i++) {
    // loop over list items
    Beam bm = arBeam[i];

    double dShortestEdgeLength = 0;
    {
      double dEps = U(0.1,"mm");
      double dHBm = bm.dH();
      double dWBm = bm.dW();
      Vector3d vecH = bm.vecZ();
      Vector3d vecW = bm.vecY();
      Vector3d vecXBm = bm.vecX();
      Point3d ptBm = bm.ptCen();
      Point3d pnts[] = bm.realBody().allVertices();
      double dLBm = bm.dL();

      Line edges[0];
      edges.append(Line(ptBm + 0.5*dHBm*vecH + 0.5*dWBm*vecW, vecXBm));
      edges.append(Line(ptBm - 0.5*dHBm*vecH + 0.5*dWBm*vecW, vecXBm));
      edges.append(Line(ptBm - 0.5*dHBm*vecH - 0.5*dWBm*vecW, vecXBm));
      edges.append(Line(ptBm + 0.5*dHBm*vecH - 0.5*dWBm*vecW, vecXBm));

      // loop over the 4 edges, and calculate the edge length.
      // To do that, find the extreme points on the edge
      for (int e=0; e<edges.length(); e++) {
        double dMin = 0, dMax = 0;

        // loop over all points
        for (int p=0; p<pnts.length(); p++) {
          // first find out if the point lies on the edge
          double dDistPntToEdge = Vector3d(edges[e].closestPointTo(pnts[p])-pnts[p]).length();
          if (dDistPntToEdge<dEps) { // point lies on the edge

             double dDistAlongXas = vecXBm.dotProduct(pnts[p]-ptBm); // is signed
             if (dDistAlongXas>dMax) dMax = dDistAlongXas;
             if (dDistAlongXas<dMin) dMin = dDistAlongXas;
          }
        } // end for p

        // calc the edge length
        double dEdgeLength = dMax-dMin;
        if (e==0 || dEdgeLength<dShortestEdgeLength) 
          dShortestEdgeLength = dEdgeLength;

      } // end for e

      // Convert to int.
      dShortestEdgeLength = int(dShortestEdgeLength + 0.5);
    } // end local scope

    // find location on beam
    Point3d ptBeamCen = bm.ptCen();
    Vector3d vecBeamX = bm.vecX();

    // convert geometry to paperspace
    ptBeamCen.transformBy(csVp);
    vecBeamX.transformBy(csVp);
   vecBeamX.normalize();
    // align vecBeamX as much as possible with the _XW, but first orient with _YW for the vertical beams
  if (_YW.dotProduct(vecBeamX)<0) vecBeamX = -vecBeamX;
   if (_XW.dotProduct(vecBeamX)<-0.1) vecBeamX = -vecBeamX;

    // find head up direction
    Vector3d vecHeadUp = _ZW.crossProduct(vecBeamX);
 
    vecHeadUp.normalize();
    
    dp.draw(("("+dShortestEdgeLength+")"), ptBeamCen, vecBeamX, vecHeadUp, propMoveFactorAlongBeam,propMoveFactorPerpendicularToBeam);
 
}


















#End
#BeginThumbnail





#End
