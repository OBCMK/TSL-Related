#Version 7
#BeginDescription
V: 1.0; Roberto Hallo (rh@hsb-cad.com) Date: 10/Jan/2007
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
U(1,"mm");

//On insert
if (_bOnInsert) 
{
	_Pt0 = getPoint (T("Select  First Point"));
	_PtG.append(getPoint(T("Select  Second Point")));

	return;
}

//Array of two Points
Point3d arptVertexs [0];
arptVertexs.append(_Pt0);
arptVertexs.append(_PtG[0]);

Map mpVertex;//Submap of vertexs

mpVertex.setPoint3dArray("VERTICES", arptVertexs );

_Map.setMap("__HSB_FASCIA_GENERATOR",mpVertex );


Vector3d vecBet (arptVertexs[1]-arptVertexs[0]);
vecBet.normalize();
Display disp (3); 


PLine plDisp(_ZW);

//plDisp.addVertex(arptVertexs[1]);
plDisp.addVertex(arptVertexs[1]+_ZW*U(25));
plDisp.addVertex(arptVertexs[1]-vecBet*U(25));
plDisp.addVertex(arptVertexs[1]-_ZW*U(25));
plDisp.addVertex(arptVertexs[1]+vecBet*U(25));
plDisp.addVertex(arptVertexs[1]+_ZW*U(25));
plDisp.addVertex(arptVertexs[1]-_ZW*U(25));
plDisp.addVertex(arptVertexs[1]+vecBet*U(25));
plDisp.addVertex(arptVertexs[1]-vecBet*U(25));
disp.draw(plDisp);




#End
#BeginThumbnail

#End
