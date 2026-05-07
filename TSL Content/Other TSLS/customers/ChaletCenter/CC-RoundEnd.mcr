#Version 8
#BeginDescription
Sets a rounding at the end of a selected beam (Log).
Select the beams (Logs) you want to apply the roundings too.
Select the point witch determines the side of the rounding. (The rounding is with a specific pattern)


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents

//KV 08.05.2009: Version 1.2: Bugfix Top beam rounding
//KV 15.05.2009: Version 1.3: Bugfix Rounding bottom beam
//



U(1,"mm");
PropDouble dRad(0,U(200),"Radius");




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
	
	
	Point3d MPtmp=bm.ptCenSolid();
	Point3d MPtmp2 =bm.ptCen();
	double mpd = VX.dotProduct(MPtmp-MPtmp2);
	Point3d MP = MPtmp2+VX*mpd;
	
	
	double dx = VX.dotProduct(_Pt0-MP);
	Point3d PtRef = MP+VX*dx;
	
	PtRef.vis(1);
	
	MP.vis(2);
	Vector3d VP=PtRef -MP;
	VP.normalize();
	VP.visualize(MP,2);
	
	
	Point3d PtIns = MP+VP*bm.solidLength()/2;	
		
	PtIns.vis(6);
	
	VX.visualize(PtRef ,1);
	VY.visualize(PtRef ,3);
	VZ.visualize(PtRef ,150);
	
				Point3d p1 =PtIns-VZ*1000+VP*100;
				Point3d p2 = PtIns +VZ*1000+VP*100;
				Point3d p3 = p2-VP*120;
				
				Point3d p4 = PtIns +VZ*75-VP*20;
				Point3d p5 = PtIns +VZ*65-VP*19;
				Point3d p6 = PtIns +VZ*45-VP*12;
				Point3d p7 = PtIns -VZ*45-VP*12;
				Point3d p8 = PtIns -VZ*65-VP*20;
				
				Point3d p9 =p1-VP*120;
				
				
				
				
				PLine plEnd(VY);
				plEnd.addVertex(p1);
				plEnd.addVertex(p2);
				plEnd.addVertex(p3);
				plEnd.addVertex(p5);
				if (VX.isCodirectionalTo(VP)){
					plEnd.addVertex(p6,112,_kCCWise);
					plEnd.addVertex(p7,90.4,_kCWise);
					plEnd.addVertex(p8,112,_kCCWise);
				}
				else{
					plEnd.addVertex(p6,112,_kCWise);
					plEnd.addVertex(p7,90.4,_kCCWise);
					plEnd.addVertex(p8,112,_kCWise);
				}
				plEnd.addVertex(p9);
				plEnd.close();
				
				plEnd.vis();
				Point3d pntClosing[0];
		
	FreeProfile fp(plEnd,pntClosing );
	
	bm.addTool(fp);
	

}



#End
#BeginThumbnail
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
A**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#__9
`

#End
