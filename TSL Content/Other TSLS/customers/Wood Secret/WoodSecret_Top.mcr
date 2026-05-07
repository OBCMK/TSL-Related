#Version 8
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Create a pinapple shaped cut at the location of the tool.
/// </summary>
/// <version value="1.0" date="2April10">Added additional offset such that the cut remains</version>


U(1,"mm");
PropDouble dL(0,U(200),"Length");




if (_bOnInsert) {
	PrEntity ssE(T("|Select a set of beams|"), Beam());
	if (ssE.go()) {
		//Beam arBm[] = ssE.beamSet();
		_Beam = ssE.beamSet();
	}

  		_Pt0 = getPoint("Select the point which determines the side");
 		 return;
}


for (int i=0;i<_Beam.length();i=i+1){
	
	Beam bm = _Beam[i];

	Vector3d VX =bm.vecX();
	Vector3d VZ = bm.vecD(_ZW);
	Vector3d VY = VX.crossProduct(VZ);
	
	Point3d MP=bm.ptCen();
	double dx = VX.dotProduct(_Pt0-MP);
	Point3d PtRef = MP+VX*dx;
	
	PtRef.vis(1);
	
	MP.vis(2);
	Vector3d VP=PtRef -MP;
	VP.normalize();
	VP.visualize(MP,2);
	
	// KR: moved the cut 0.01 mm inwards, such that the cut remains
	Point3d PtIns = MP+VP*(bm.dL()/2+U(0.01));
	double dW2 = bm.dW()/2;

	double Pi = 4*atan(1);
	
	double Alfa = atan(dL/dW2);
	double Beta = Pi /2 - Alfa;
	double dRad = dL/(sin(2*Beta));
		
	PtIns.vis(6);
	
	VX.visualize(PtRef ,1);
	VY.visualize(PtRef ,3);
	VZ.visualize(PtRef ,150);
	
	Point3d p1 =PtIns ;
	Point3d p2 = PtIns +VZ*dW2-VP*dL;
	Point3d p3 = p2+VZ*dL;
	Point3d p4 =p1+VP*dL*2;
	
	
	
	
	PLine plEnd(VY);
	plEnd.addVertex(p1);
	if (VX.isCodirectionalTo(VP)){
		plEnd.addVertex(p2,dRad,_kCCWise);
	}
	else{
		plEnd.addVertex(p2,dRad,_kCWise);
	}
	plEnd.addVertex(p3);
	plEnd.addVertex(p4);
	plEnd.close();
	
	plEnd.vis();
	Point3d pntClosing[0];
	
	FreeProfile fp(plEnd,pntClosing );
	
	bm.addTool(fp);
	
	
	
	
	 p1 =PtIns ;
	 p2 = PtIns -VZ*dW2-VP*dL;
	 p3 = p2-VZ*dL;
	 p4 =p1+VP*dL*2;
	
	
	
	
	PLine plEnd2(VY);
	plEnd2.addVertex(p1);
	if (VX.isCodirectionalTo(VP)){
		plEnd2.addVertex(p2,dRad,_kCWise);
	}
	else{
		plEnd2.addVertex(p2,dRad,_kCCWise);
	}
	plEnd2.addVertex(p3);
	plEnd2.addVertex(p4);
	plEnd2.close();
	
	plEnd2.vis();
	
	FreeProfile fp2(plEnd2,pntClosing );
	
	bm.addTool(fp2);
	

	
	
	 p1 =PtIns ;
	 p2 = PtIns -VY*dW2-VP*dL;
	 p3 = p2-VY*dL;
	 p4 =p1+VP*dL*2;
	
	PLine plEnd3(VZ);
	plEnd3.addVertex(p1);
	if (VX.isCodirectionalTo(VP)){
		plEnd3.addVertex(p2,dRad,_kCCWise);
	}
	else{
		plEnd3.addVertex(p2,dRad,_kCWise);
	}
	plEnd3.addVertex(p3);
	plEnd3.addVertex(p4);
	plEnd3.close();
	
	plEnd3.vis();
	
	FreeProfile fp3(plEnd3,pntClosing );
	
	bm.addTool(fp3);
	
	
		
	 p1 =PtIns ;
	 p2 = PtIns+VY*dW2-VP*dL;
	 p3 = p2+VY*dL;
	 p4 =p1+VP*dL*2;
	
	PLine plEnd4(VZ);
	plEnd4.addVertex(p1);
	if (VX.isCodirectionalTo(VP)){
		plEnd4.addVertex(p2,dRad,_kCWise);
	}
	else{
		plEnd4.addVertex(p2,dRad,_kCCWise);
	}
	plEnd4.addVertex(p3);
	plEnd4.addVertex(p4);
	plEnd4.close();
	
	plEnd4.vis();
	
	FreeProfile fp4(plEnd4,pntClosing );
	
	bm.addTool(fp4);


}


#End
#BeginThumbnail



#End
