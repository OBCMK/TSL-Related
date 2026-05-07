#Version 8
#BeginDescription
CS
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//Units
U(1,"mm");
if(_bOnInsert)
{
	_Viewport.append(getViewport(T("Select a viewport")));
	
	showDialog();
	
	return;

}//end bOnInsert

setMarbleDiameter(U(10));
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
//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Display dp(-1);
//dp.dimStyle("KOS-Model Dims"); // dimstyle was adjusted for display in paper space, sets textHeight
dp.dimStyle("KOS-Walls"); // dimstyle was adjusted for display in paper space, sets textHeight
dp.textHeight(4);
//Temporary text for TSL editing
//dp.draw("Wall Dim Test",_Pt0,_XW,_YW,1,1);


//Vectors in paper space
Vector3d vxps = _XW;//vx; vxps.transformBy(ms2ps);
Vector3d vyps = _YW;//vy; vyps.transformBy(ms2ps);
Vector3d vzps = _ZW;//vz; vzps.transformBy(ms2ps);

//Collect all the beams that exist in the element
Beam arBm[] = el.beam();

//Collect All points for vertices of beams and beams for each of the points collected
Beam bmBeamPoint[0];
Point3d AllBeamVertices[0];
for(int i=0;i<arBm.length();i++)
{
	Beam bm=arBm[i];
	Body bd=bm.realBody();
	Point3d BeamVertices[]=bd.allVertices();
	AllBeamVertices.append(BeamVertices);
	for(int j=0;j<BeamVertices.length();j++)
	{
		bmBeamPoint.append(bm);
	}
}
//Extract the plane in contact with the face of the element
Plane ElementXYPlane(el.ptOrg(),vz);
//Project all vertex points to the plane and create the convex hull encompassing all the vertices
Point3d ptProjectedPoints[]=ElementXYPlane.projectPoints(AllBeamVertices);
PLine plHull;
plHull.createConvexHull(ElementXYPlane,ptProjectedPoints);
//plHull.vis();
//Analyze convex hull points to find any segments that lie in the same direction and remove points
//that are excess
Point3d arPt[] = plHull.vertexPoints(TRUE);
if( arPt.length() < 2 )return;
PLine plNew(vz);
//Analyze initial point with last point and next point
Vector3d v1(arPt[0] - arPt[arPt.length()-1]);
Vector3d v2(arPt[1] - arPt[0]);
double nresult1=v1.crossProduct(v2).length();
if( v1.crossProduct(v2).length() > 0.01 ) 
{
	plNew.addVertex(arPt[0]);
}
else
{
	plNew.addVertex(arPt[arPt.length()-1]);
}
//Analyze all other points
for( int i=1;i<(arPt.length()-1);i++ )
{
	Vector3d v3(arPt[i] - arPt[i-1]);
	v3.normalize();
	Vector3d v4(arPt[i+1] - arPt[i]);
	v4.normalize();
	double nresult2=v3.crossProduct(v4).length();
	if( v3.crossProduct(v4).length() > 0.01 ) plNew.addVertex(arPt[i]);
	
}
//Analyze last point with previous and first points
Vector3d v5(arPt[arPt.length()-1] - arPt[arPt.length()-2]);
Vector3d v6(arPt[0] - arPt[arPt.length()-1]);
double nresult3=v5.crossProduct(v6).length();
if( v5.crossProduct(v6).length() > 0.01 ) 
{
	plNew.addVertex(arPt[arPt.length()-1]);
}
else
{
	plNew.addVertex(arPt[0]);
}
//Close polyline...analysis complete
plNew.close();
//plNew.vis();
//Create array of points defining the new vertices of the convex hull
Point3d ptVertexPoints[]=plNew.vertexPoints(TRUE);
//Create arrays that ascertain the segment being analysed and the bounding beams that lie along the segment
Point3d ptSegmentOrig[0];
Point3d ptSegmentEnd[0];
Point3d ptSegmentNoParallelBeamsOrig[0];
Point3d ptSegmentNoParallelBeamsEnd[0];
Beam bmBounding[0];
//Check segment created by first and last points
Point3d ptA=ptVertexPoints[ptVertexPoints.length()-1];
Point3d ptB=ptVertexPoints[0];
Vector3d vecAB=ptB-ptA;
//vecAB.vis(ptA);
Beam bmPar1[]=vecAB.filterBeamsParallel(arBm);

if(bmPar1.length()!=0)
{
	double dDist;
	Beam bmClosest[0];
	//Find beams closest to vector
	for(int i=0;i<bmPar1.length();i++)
	{
		Beam bmCurr=bmPar1[i];
		//bmCurr.realBody().vis();
		Point3d pt=bmCurr.ptCen();
		Vector3d vToCentre=pt-ptA;
		vecAB.normalize();
		//Find projection of point pt onto vector AB
		double dPrjPt=vToCentre.dotProduct(vecAB);
		//Find perpendicular
		double dPerpDist=sqrt(sqr(vToCentre.length())-sqr(dPrjPt));
		if(i==0)
		{
			dDist=dPerpDist;
			bmClosest.append(bmCurr);
		}
		else
		{
			//If any are found that are less than the current, then reset beam and reset array
			double	dDifference=abs(dDist-dPerpDist);
			if(dPerpDist<dDist && dDifference>U(10))
			{
				dDist=dPerpDist;					
				bmClosest.setLength(0);
				bmClosest.append(bmCurr);
			}

			if(dDifference=0 || dDifference<U(10))
			{
				bmClosest.append(bmCurr);
			}
		
		}
	}
	for(int i=0;i<bmClosest.length();i++)
	{
		ptSegmentOrig.append(ptA);
		ptSegmentEnd.append(ptB);
		bmBounding.append(bmClosest[i]);
		//bmClosest[i].realBody().vis();
	}
}
else
{
	ptSegmentNoParallelBeamsOrig.append(ptA);
	ptSegmentNoParallelBeamsEnd.append(ptB);
}
//Check all other segments
for(int i=0;i<ptVertexPoints.length()-1;i++)
{
	Point3d ptC=ptVertexPoints[i];
	Point3d ptD=ptVertexPoints[i+1];
	Vector3d vecCD=ptD-ptC;
	//vecCD.vis(ptC);
	Beam bmPar2[]=vecCD.filterBeamsParallel(arBm);
	
	if(bmPar2.length()!=0)
	{
		double dDist;
		Beam bmClosest[0];
		//Find beams closest to vector
		for(int j=0;j<bmPar2.length();j++)
		{
			Beam bmCurr=bmPar2[j];
			//bmCurr.realBody().vis();	
			Point3d pt=bmCurr.ptCen();
			Vector3d vToCentre=pt-ptC;
			vecCD.normalize();
			//Find projection of point pt onto vector CD
			double dPrjPt=vToCentre.dotProduct(vecCD);
			//Find perpendicular
			double dPerpDist=sqrt(sqr(vToCentre.length())-sqr(dPrjPt));
			if(j==0)
			{
				dDist=dPerpDist;
				bmClosest.append(bmCurr);
			}
			else
			{
				//If any are found that are less than the current, then reset beam and reset array
				double	dDifference=abs(dDist-dPerpDist);
				if(dPerpDist<dDist && dDifference>U(10))
				{
					dDist=dPerpDist;
					bmClosest.setLength(0);
					bmClosest.append(bmCurr);
				}

				if(dDifference=0 || dDifference<U(10))
				{
					bmClosest.append(bmCurr);
				}
			}
		}
		for(int j=0;j<bmClosest.length();j++)
		{
			ptSegmentOrig.append(ptC);
			ptSegmentEnd.append(ptD);
			bmBounding.append(bmClosest[j]);
			//bmClosest[j].realBody().vis();
		}
	}
	else
	{
		ptSegmentNoParallelBeamsOrig.append(ptC);
		ptSegmentNoParallelBeamsEnd.append(ptD);

	}

}
//Deal with segments that do not have any parrallel beam
for(int i=0;i<ptSegmentNoParallelBeamsOrig.length();i++)
{
	Beam bmClosestToSegment[0];
	int nIntervalDistance=U(30);
	Point3d ptOrig=ptSegmentNoParallelBeamsOrig[i];
	Point3d ptEnding=ptSegmentNoParallelBeamsEnd[i];
	LineSeg segNoParallelBeams(ptOrig,ptEnding);
	Vector3d vecSegment=ptEnding-ptOrig;
	vecSegment.vis(ptOrig);
	int nVectorLength=vecSegment.length();
	vecSegment.normalize();
	//Get vector normal to the segment
	Vector3d vecSegNormal=vecSegment.crossProduct(vz);
	int nNumberOfIntervals=nVectorLength/nIntervalDistance;
	PLine plNearestSegments[0];
	//Go along segment at nIntervals and find all beams closest to the segment
	for(int x=0;x<nNumberOfIntervals;x++)
	{
		//Ignore first and last point
		if(x==0 || x==nNumberOfIntervals-1)
		{
			continue;
		}
		Point3d ptStartPointOnSegment=ptOrig+(x*nIntervalDistance*vecSegment);
		Line lnSegNormal(ptStartPointOnSegment,vecSegNormal);
		lnSegNormal.vis(1);
		int nFirstIntersectFound=0;
		Beam bmClosest;
		PLine plBmClosestSegment;
		double dDistanceToClosestPoint;
		for(int y=0;y<arBm.length();y++)
		{
			
			Beam bmCurr=arBm[y];
			Body bd=bmCurr.realBody();
			Point3d ptIntersect[]=bd.intersectPoints(lnSegNormal);
			PlaneProfile ppTemp=bd.shadowProfile(ElementXYPlane);
			PLine plBdRings[]=ppTemp.allRings();
			PLine plAll[0];
			for(	int z=0;z<plBdRings.length();z++)
			{
				PLine plCurr=plBdRings[z];
				//Get the points that define segments of each of the polylines
				Point3d ptAllSegments[]=plCurr.vertexPoints(TRUE);
				//Retrieve all line segments that belong to the beams
				//first line segment is between the last point and first point
				PLine plFirstLastPoints(ptAllSegments[ptAllSegments.length()-1],ptAllSegments[0]);
				plAll.append(plFirstLastPoints);
				for(int k=0;k<ptAllSegments.length()-1;k++)
				{
					PLine pl(ptAllSegments[k],ptAllSegments[k+1]);
					plAll.append(pl);
				}
			}
			if(ptIntersect.length()!=0)
			{
				Point3d ptIntersectOrdered[]=lnSegNormal.orderPoints(ptIntersect);
				if(nFirstIntersectFound==0)
				{
					Point3d ptClosest=ptIntersectOrdered[0];
					for(int z=0;z<plAll.length();z++)
					{
						PLine plCurr=plAll[z];
						
						int nClosestSegmentFound=plCurr.isOn(ptClosest);
						if(nClosestSegmentFound==1)
						{
							plBmClosestSegment=plCurr;							
						}
						
					}
					dDistanceToClosestPoint=abs((ptClosest-ptStartPointOnSegment).length());
					bmClosest=bmCurr;
					nFirstIntersectFound=1;
				}
				else
				{
					Point3d ptClosest=ptIntersectOrdered[0];
					
					double dDistanceToPoint=abs((ptClosest-ptStartPointOnSegment).length());
					if(dDistanceToPoint<dDistanceToClosestPoint)
					{
						bmClosest=bmCurr;
						dDistanceToClosestPoint=dDistanceToPoint;
	
						for(int z=0;z<plAll.length();z++)
						{
							PLine plCurr=plAll[z];
							int nClosestSegmentFound=plCurr.isOn(ptClosest);
							if(nClosestSegmentFound==1)
							{
								plBmClosestSegment=plCurr;							
							}
						}
					}
				}
			}
		}
		//bmClosest.realBody().vis();
		//plBmClosestSegment.vis(3);
		
		int nFoundBounding=bmBounding.find(bmClosest);
		if(bmClosestToSegment.length()==0  && nFoundBounding==-1)
		{
			bmClosestToSegment.append(bmClosest);
		}
		else
		{
			int nFoundClosest=bmClosestToSegment.find(bmClosest);
			
			if(nFoundClosest==-1 && nFoundBounding==-1)
			{
				bmClosestToSegment.append(bmClosest);
			}
		}
		if(plNearestSegments.length()==0)
		{
			plNearestSegments.append(plBmClosestSegment);
		}
		else
		{
			//Check if there are existing segments with the same direction
			int nFound=0;
			for(int z=0;z<plNearestSegments.length();z++)
			{
				PLine plCurr=plNearestSegments[z];
				Vector3d vecCurr=plCurr.ptStart()-plCurr.ptEnd();
				Vector3d vecNearSeg=plBmClosestSegment.ptStart()-plBmClosestSegment.ptEnd();
				//Check if they are parallel
				Vector3d vecCP=vecCurr.crossProduct(vecNearSeg);
				double dVecCPMagnitude=vecCP.length();
				//Check distance bet the two
				Vector3d vecCPNorm=vecCP.normal();				
				Vector3d vecBetweenVectors=plCurr.ptStart()-plBmClosestSegment.ptStart();
				double dDistBetweenVectors=abs(vecBetweenVectors.dotProduct(vecCPNorm));
				if(dVecCPMagnitude<U(0.01) && dDistBetweenVectors<U(0.01))
				{
					nFound=1;
				}
			}
			if(nFound==1)
			{
				continue;
			}
			else
			{
				plNearestSegments.append(plBmClosestSegment);
			}
		}

	}
	for(int j=0;j<bmClosestToSegment.length();j++)
	{
		bmBounding.append(bmClosestToSegment[j]);
		ptSegmentOrig.append(plNearestSegments[j].ptEnd());
		ptSegmentEnd.append(plNearestSegments[j].ptStart());
	}

	/*
	PlaneProfile ppBmClosestToSegment;
	//Create Plane profile from beams that have been found to be closest to the segment that has no parallel beams
	for(int j=0;j<bmClosestToSegment.length();j++)
	{
		Body bdCurr=bmClosestToSegment[j].realBody();
		PlaneProfile ppTemp=bdCurr.shadowProfile(ElementXYPlane);
		
		if(j==0)
		{
			ppBmClosestToSegment=ppTemp;
		}
		else
		{
			ppBmClosestToSegment.unionWith(ppTemp);
		}
	}		
	//Break Plane profile into segments and find the closest segment to the Segment with no parallel beams
	PLine plBmClosestToSegment[]=ppBmClosestToSegment.allRings();
	for(int j=0;j<plBmClosestToSegment.length();j++)
	{
		PLine plCurr=plBmClosestToSegment[j];
		//plCurr.vis(4);
		//Get the points that define segments of each of the polylines
		Point3d ptAllSegments[]=plCurr.vertexPoints(TRUE);
		LineSeg segAll[0];
		//Retrieve all line segments that belong to the beams
		//first line segment is between the last point and first point
		LineSeg segFirstLastPoints(ptAllSegments[ptAllSegments.length()-1],ptAllSegments[0]);
		segAll.append(segFirstLastPoints);
		for(int k=0;k<ptAllSegments.length()-1;k++)
		{
			LineSeg seg(ptAllSegments[k],ptAllSegments[k+1]);
			segAll.append(seg);
		}
		//Find segment that is closest to segment with no parallel beams using distance from mid point of the segments that have been retrieved
		//and segment of no parallel beams
		for(int k=0;k<segAll.length();k++)
		{
			//Check if segment is the same as vector defined when searching for closest beams, and append to bmBounding and Point Segment arrays
			LineSeg segCurr=segAll[k];
			segCurr.vis(4);
			Vector3d vecSegCurr=segCurr.ptStart()-segCurr.ptEnd();
			//segCurr.ptStart().vis(1);
			
			/*
			for(int z=0;z<plNearestSegments.length();z++)
			{
				PLine plCurrSegPrevFound=plNearestSegments[z];
				//plCurrSegPrevFound.vis(1);
				Vector3d vecCheckCurr=plCurrSegPrevFound.ptStart()-plCurrSegPrevFound.ptEnd();
				//check if vectors are parallel
				Vector3d vecCrossProduct=vecCheckCurr.crossProduct(vecSegCurr);
				//vecCrossProduct.vis(segCurr.ptStart());
				double nDirCheck=vecCrossProduct.length();
				//check what the perpendicular distance is between the two vectors 
				Vector3d vecCrossProductNorm=vecSegCurr.normal();				
				Vector3d vecBetweenParallelVectors=segCurr.ptStart()-plCurrSegPrevFound.ptStart();
				vecBetweenParallelVectors.normalize();
				
				double dDistBetweenVectors=abs(vecCheckCurr.dotProduct(vecSegCurr));	
				if(nDirCheck<U(0.01) && dDistBetweenVectors<U(0.01))
				{
					//Add to array for origins of segments and ends of segments
					//vecBetweenParallelVectors.vis(plCurrSegPrevFound.ptStart(),3);
					//segCurr.vis(1);
					plCurrSegPrevFound.vis();
					ptSegmentOrig.append(segCurr.ptStart());
					ptSegmentEnd.append(segCurr.ptEnd());
				}
			}
			
			
		}
		
	}
	*/
	
	
}
//Loop through all bounding beams to find any duplicate items and remove thier relevant segments
for(int i=0;i<bmBounding.length();)
{
	Beam bmCurr=bmBounding[i];
	int nFound=bmBounding.find(bmCurr);
	if(nFound!=i)
	{
		bmBounding.removeAt(i);
		ptSegmentOrig.removeAt(i);
		ptSegmentEnd.removeAt(i);
		i=0;
	}
	else
	{
		i++;
	}
}
//DEBUG ONLY
/* 
for(int i=0;i<bmBounding.length();i++)
{
	bmBounding[i].realBody().vis(10);
}
*/
//Make copy of the array as the original array may be of use in later code
Beam bmBoundingCopy[0];
bmBoundingCopy.append(bmBounding);
//Loop through all beams creating their relevant dim lines
for(int i=0;i<bmBoundingCopy.length();)
{
	//Check beam and remove from list as it would be added to the dimensioning array
	Beam bmDim[0];
	Point3d ptU=ptSegmentOrig[i];
	Point3d ptV=ptSegmentEnd[i];
	Vector3d vecA=ptV-ptU;
	//ptV.vis(20);
	//ptU.vis(3);
	//vecA.vis(ptU);
	vecA.normalize();
	Beam bmCurr=bmBoundingCopy[i];
	bmDim.append(bmCurr);
	bmBoundingCopy.removeAt(i);
	ptSegmentOrig.removeAt(i);
	ptSegmentEnd.removeAt(i);
	//Loop through all bounding beams to find if there are multiple beams that lie along the same segment and
	//add them to the array that deals with dimensioning up the beams.  Remove them from the bounding beams as they
	//will already be now catered for
	for(int j=0;j<bmBoundingCopy.length();j++)
	{
		Point3d ptX=ptSegmentOrig[j];
		Point3d ptY=ptSegmentEnd[j];
		Vector3d vecPtOCompare=ptX-ptU;
		Vector3d vecPtECompare=ptY-ptV;
		if(vecPtOCompare.length()<U(0.01) && vecPtECompare.length()<U(0.01))
		{
			bmDim.append(bmBoundingCopy[j]);
			bmBoundingCopy.removeAt(j);
			ptSegmentOrig.removeAt(j);
			ptSegmentEnd.removeAt(j);
			j=0;
		}
		else
		{
			j++;
		}

	}
	//Create line for projection of points for dimensioning purposes
	Line ln(ptU,vecA);
	//ln.vis();
	Point3d ptVertices[0];
	//Add initial segment points to act as extreme points for dimensioning, since they are derived initially
	//from the beams themselves
	ptVertices.append(ptU);
	ptVertices.append(ptV);
	//If there is only one beam in the dimensioning list then there is no need to dimension the beam alone
	//the extereme points will suffice, else get the rest of the beams and their relevant vertices for dimensioning
	//(Possible improvement to this code to not dimension the plates if applicable)
	if(bmDim.length()>1)
	{
		for(int j=0;j<bmDim.length();j++)
		{		

			Beam bm=bmDim[j];
			Body bd=bm.realBody();
			ptVertices.append(bd.allVertices());
			//bd.vis(5);
		}
	}
	
	Point3d ptVerticesProjected[]=ln.projectPoints(ptVertices);
	Point3d ptVerticesProjectedOrdered[]=ln.orderPoints(ptVertices);
	//Produce dimlines
	int dVecElX=vx.dotProduct(vecA);
	int dVecElY=vy.dotProduct(vecA);
	Point3d ptDimPos;

	Vector3d vecAPerp;
	DimLine dl;
	Dim dm;
	int nDimDistance=U(300);
	//Reorient dimension lines and text, based on their vectors
	if(dVecElX==0 && dVecElY>0)
	{
		vecAPerp=vecA.crossProduct(el.vecZ());
		ptDimPos=ptU-vecAPerp*nDimDistance;
		dl=DimLine(ptDimPos,vecA,-vecAPerp);	
		dm=Dim(dl,ptVerticesProjectedOrdered,"<>","{<>}",_kDimDelta);

	}
	else if(dVecElX==0 && dVecElY<0)
	{
		vecAPerp=vecA.crossProduct(el.vecZ());
		ptDimPos=ptU-vecAPerp*nDimDistance;
		dl=DimLine(ptDimPos,vecA,-vecAPerp);			
		dm=Dim(dl,ptVerticesProjectedOrdered,"<>","{<>}",_kDimDelta);
		dm.setReadDirection(vecA);
	}
	else if(dVecElX<0 && dVecElY==0)
	{
		vecAPerp=vecA.crossProduct(el.vecZ());
		ptDimPos=ptU-vecAPerp*nDimDistance;
		dl=DimLine(ptDimPos,vecA,-vecAPerp);			
		dm=Dim(dl,ptVerticesProjectedOrdered,"<>","{<>}",_kDimDelta);
		dm.setReadDirection(vecA);
	}
	else if(dVecElX>0 && dVecElY==0)
	{
		vecAPerp=vecA.crossProduct(el.vecZ());
		ptDimPos=ptU-vecAPerp*nDimDistance;
		dl=DimLine(ptDimPos,vecA,-vecAPerp);			
		dm=Dim(dl,ptVerticesProjectedOrdered,"<>","{<>}",_kDimDelta);
	}
	else
	{
		vecAPerp=vecA.crossProduct(el.vecZ());
		ptDimPos=ptU-vecAPerp*nDimDistance;
		dl=DimLine(ptDimPos,vecA,-vecAPerp);			
		dm=Dim(dl,ptVerticesProjectedOrdered,"<>","{<>}",_kDimDelta);
		dm.setReadDirection(vecA);
	}	
	//	vecA.vis(ptDimPos);
	dm.transformBy(ms2ps);
	dp.draw(dm);
	bmDim.setLength(0);
}

//Diagonal Distance Maximum
int dMaximumDiag=0;
//If shape is a triangle then there is no point getting a diagonal dimension
if(ptVertexPoints.length()>3)
{
	//Loop through all vertex points and get all lengths of segments which do not belong to the convex hull and find maximum
	for(int i=0;i<ptVertexPoints.length();i++)
	{
		Point3d ptCurrI=ptVertexPoints[i];
		for(int j=0;j<ptVertexPoints.length();j++)
		{
			Point3d ptCurrJ=ptVertexPoints[j];
			if(i!=j)
			{
				//Fist Point
				if((i==0 && j!=ptVertexPoints.length()-1) & (i==0 && j!=i+1))
				{
					int dDist=abs((ptCurrJ-ptCurrI).length());
					if(dDist>dMaximumDiag)
					{
						dMaximumDiag=dDist;
					}
				}
				//Last Point
				if((i==ptVertexPoints.length()-1 && j!=ptVertexPoints.length()-2) & (i==ptVertexPoints.length()-1 && j!=0))
				{
					int dDist=abs((ptCurrJ-ptCurrI).length());
					if(dDist>dMaximumDiag)
					{
						dMaximumDiag=dDist;
					}
				}			
				//Other Points
				else if((i!=0 && j!=i-1 && i!=ptVertexPoints.length()-1) & (i!=0 && j!=i+1 && i!=ptVertexPoints.length()-1))
				{
					int dDist=abs((ptCurrJ-ptCurrI).length());
					if(dDist>dMaximumDiag)
					{
						dMaximumDiag=dDist;
					}
				}
				
			}
		}
	}
}
//Diagonal Distance drawn
if(dMaximumDiag!=0)
{
	dp.draw("Diag. Dim = "+dMaximumDiag+"mm",_Pt0,_XW,_YW,1,1);
}

//Dimensioning for openings
//Check if element has any openings
int nOpeningCheck=el.opening().length();
if(nOpeningCheck!=0)
{
	Opening opAll[]=el.opening();
	//Collect all polylines that define the opening
	PLine plAll[0];
	for(int i=0;i<opAll.length();i++)
	{
		Opening opCurr=opAll[i];
		PLine pl=opCurr.plShape();
		pl.vis();
		plAll.append(pl);
	}
	//For each opening pline check for parallel segments

	for(int i=0;i<plAll.length();i++)
	{
		Point3d ptOpSegA[0];
		Point3d ptOpSegB[0];
		Point3d ptBdSegA[0];
		Point3d ptBdSegB[0];
		PLine plCurr=plAll[i];
		Point3d ptOpVertex[]=plCurr.vertexPoints(0);
		Point3d ptOpSegStart[0];
		Point3d ptOpSegEnd[0];
		//Check if any of the opening segments are parallel to each.  If any are found, pick the closest segment to the el.pt0
		for(int j=0;j<ptOpVertex.length()-1;j++)
		{
			Point3d ptStartPointCurrent=ptOpVertex[j];
			Point3d ptEndPointCurrent=ptOpVertex[j+1];
			Vector3d vecOpSegCurrent=ptStartPointCurrent-ptEndPointCurrent;
			vecOpSegCurrent.normalize();
			for(int k=0;k<ptOpVertex.length()-1;k++)
			{
				//Loop through all segments to find any possible parallel segments
				if(k!=j)
				{
					Point3d ptStartPointToCheck=ptOpVertex[k];
					Point3d ptEndPointToCheck=ptOpVertex[k+1];
					Vector3d vecOpSegToCheck=ptStartPointToCheck-ptEndPointToCheck;
					vecOpSegToCheck.normalize();
					int nOpSegParallel=vecOpSegCurrent.isParallelTo(vecOpSegToCheck);
					if(nOpSegParallel==1)
					{
						//Parallel segment has been found. Find which of the two segments is closer to the element origin
						//Element horizontal vector is vx
						Vector3d vecOrigSPCurrent=ptStartPointCurrent-el.ptOrg();
						Vector3d vecOrigSPCheck=ptStartPointToCheck-el.ptOrg();
						double dLengthCurrent=vx.dotProduct(vecOrigSPCurrent);
						double dLengthCheck=vx.dotProduct(vecOrigSPCheck);
						if(dLengthCurrent<dLengthCheck)
						{
							ptOpSegStart.append(ptStartPointCurrent);
							ptOpSegEnd.append(ptEndPointCurrent);
						}
						else
						{
							ptOpSegStart.append(ptStartPointToCheck);
							ptOpSegEnd.append(ptEndPointToCheck);

						}
					}
				}
			}
		}
	
		//Seach for duplicates
		for(int j=0;j<ptOpSegStart.length();j++)
		{
			Point3d ptOpSegStartCurrent=ptOpSegStart[j];
			Point3d ptOpSegEndCurrent=ptOpSegEnd[j];
			for(int k=0;k<ptOpSegStart.length();)
			{
				if(j!=k)
				{
					Point3d ptOpSegStartToCheck=ptOpSegStart[k];
					Point3d ptOpSegEndToCheck=ptOpSegEnd[k];
					double dOpSegStartLength=abs((ptOpSegStartToCheck-ptOpSegStartCurrent).length());
					double dOpSegEndLength=abs((ptOpSegEndToCheck-ptOpSegEndCurrent).length());			
					if(dOpSegStartLength<U(0.01) && dOpSegEndLength<U(0.01))
					{
						//Duplicate segment found, remove
						ptOpSegStart.removeAt(k);
						ptOpSegEnd.removeAt(k);
						k=0;
					}
					else
					{
						k++;
					}
				}
				else
				{
					k++;
				}
					
			}
		}
		for(int j=0;j<ptOpSegStart.length();j++)
		{
			//Define the segment that is under check
			Point3d ptStartPoint=ptOpSegStart[j];
			Point3d ptEndPoint=ptOpSegEnd[j];
			Vector3d vecOpSeg=ptEndPoint-ptStartPoint;
			vecOpSeg.normalize();
			//Check if Last/First Segment of Convex Hull is Parallel
			Point3d ptU=ptVertexPoints[ptVertexPoints.length()-1];
			Point3d ptV=ptVertexPoints[0];
			Vector3d vecLFBoundSeg=ptV-ptU;
			vecLFBoundSeg.normalize();
			double dOpSegFBound=abs(vecOpSeg.dotProduct(vecLFBoundSeg));
			if(dOpSegFBound<U(0.01))
			{
				//Perpendicular found, add segments to array
				ptOpSegA.append(ptStartPoint);
				ptOpSegB.append(ptEndPoint);
				ptBdSegA.append(ptU);
				ptBdSegB.append(ptV);
			}
			
			//Check if any other Segment of Convex Hull is Pependicular
			for(int k=0;k<ptVertexPoints.length()-1;k++)
			{
				Point3d ptW=ptVertexPoints[k];
				Point3d ptX=ptVertexPoints[k+1];
				Vector3d vecOtherBoundingSeg=ptX-ptW;
				vecOtherBoundingSeg.normalize();
				double dOpSegOtherBound=abs(vecOpSeg.dotProduct(vecOtherBoundingSeg));
				if(dOpSegOtherBound<U(0.01))
				{
					//Parallel found, add segments to array
					ptOpSegA.append(ptStartPoint);
					ptOpSegB.append(ptEndPoint);
					ptBdSegA.append(ptW);
					ptBdSegB.append(ptX);
				}				
			}
		}

		for(int j=0;j<ptOpSegA.length();j++)
		{
			Point3d ptDimLineArray[0];
			Point3d ptOpSegFirstPoint=ptOpSegA[j];
			Point3d ptOpSegSecPoint=ptOpSegB[j];
			Vector3d vecOpSeg=(ptOpSegSecPoint-ptOpSegFirstPoint);
			Point3d ptBdSegFirstPoint=ptBdSegA[j];
			Point3d ptBdSegSecPoint=ptBdSegB[j];
			Vector3d vecBdSeg=(ptBdSegSecPoint-ptBdSegFirstPoint);
			vecBdSeg.normalize();
			//Get Vector normal to plane
			Vector3d vecBdSegNorm=vecBdSeg.crossProduct(vz);
			Plane plBdSeg(ptBdSegFirstPoint,vecBdSegNorm);
			//Project first point to plane
			Point3d ptBdProjectedPoint=ptOpSegFirstPoint.projectPoint(plBdSeg,0);
			ptDimLineArray.append(ptBdProjectedPoint);
			ptDimLineArray.append(ptOpSegFirstPoint);
			ptDimLineArray.append(ptOpSegSecPoint);		

			for(int k=0;k<ptOpSegA.length();)
			{
				if(k!=j)
				{
					Point3d ptOpSegFirstPointCheck=ptOpSegA[k];
					Point3d ptOpSegSecPointCheck=ptOpSegB[k];
					double dFirstDist=abs((ptOpSegFirstPoint-ptOpSegFirstPointCheck).length());
					double dSecondDist=abs((ptOpSegSecPoint-ptOpSegSecPointCheck).length());		
					if(dFirstDist<U(0.01) && dSecondDist<U(0.01))
					{
						//Re-occurence of opening segment found
						Point3d ptBdSegFirstPointCheckArray=ptBdSegA[k];
						Point3d ptBdSegSecPointCheckArray=ptBdSegB[k];
						Vector3d vecBdSegCheck=(ptBdSegSecPointCheckArray-ptBdSegFirstPointCheckArray);
						vecBdSegCheck.normalize();
						//Get Vectorn normal to plane
						Vector3d vecBdSegCheckNorm=vecBdSegCheck.crossProduct(vz);
						Plane plBdSeg(ptBdSegFirstPointCheckArray,vecBdSegCheckNorm);
						//Project first point to plane
						Point3d ptBdProjectedPoint=ptOpSegFirstPointCheck.projectPoint(plBdSeg,0);
						ptDimLineArray.append(ptBdProjectedPoint);
						ptOpSegA.removeAt(k);
						ptOpSegB.removeAt(k);
						ptBdSegA.removeAt(k);
						ptBdSegB.removeAt(k);
						k=0;
					}
					else
					{
						k++;
					}
				}
				else
				{
					k++;
				}
			}
			vecOpSeg.normalize();
			Line lnDimPoints(ptOpSegFirstPoint, vecOpSeg);
			Point3d ptDimLineArrayOrd[]=lnDimPoints.orderPoints(ptDimLineArray,0);
			//	DimLine dlOpening(ptDimLineArrayOrd[0],vy,vy);	
			//	Dim dmOpening(dlOpening,ptDimLineArrayOrd,"<>","{<>}",_kDimDelta);
			//Produce dimlines
			int dVecElX=vx.dotProduct(vecOpSeg);
			int dVecElY=vy.dotProduct(vecOpSeg);
			Point3d ptDimPosOpe;
		
			Vector3d vecAPerpOpe;
			DimLine dlOpening;
			Dim dmOpening;
			int nDimDistanceOpe=U(320)*(i+0.5);		
			Point3d ptDimOriginalPoint=ptDimLineArrayOrd[0];	
			ptDimOriginalPoint.vis();

			//Reorient dimension lines and text, based on their vectors
			if(dVecElX==0 && dVecElY>0)
			{
				vecAPerpOpe=vecOpSeg.crossProduct(el.vecZ());
				ptDimPosOpe=ptDimOriginalPoint-vecAPerpOpe*nDimDistanceOpe;
				dlOpening=DimLine(ptDimPosOpe,vecOpSeg,-vecAPerpOpe);	
				dmOpening=Dim(dlOpening,ptDimLineArrayOrd,"<>","{<>}",_kDimDelta);
		
			}
			else if(dVecElX==0 && dVecElY<0)
			{
				vecAPerpOpe=vecOpSeg.crossProduct(el.vecZ());
				ptDimPosOpe=ptDimOriginalPoint-vecAPerpOpe*nDimDistanceOpe;
				dlOpening=DimLine(ptDimPosOpe,vecOpSeg,-vecAPerpOpe);			
				dmOpening=Dim(dlOpening,ptDimLineArrayOrd,"<>","{<>}",_kDimDelta);
				dmOpening.setReadDirection(vecOpSeg);
			}
			else if(dVecElX<0 && dVecElY==0)
			{
				vecAPerpOpe=vecOpSeg.crossProduct(el.vecZ());
				ptDimPosOpe=ptDimOriginalPoint-vecAPerpOpe*nDimDistanceOpe;
				dlOpening=DimLine(ptDimPosOpe,vecOpSeg,-vecAPerpOpe);			
				dmOpening=Dim(dlOpening,ptDimLineArrayOrd,"<>","{<>}",_kDimDelta);
				dmOpening.setReadDirection(vecOpSeg);
			}
			else if(dVecElX>0 && dVecElY==0)
			{
				vecAPerpOpe=vecOpSeg.crossProduct(el.vecZ());
				ptDimPosOpe=ptDimOriginalPoint-vecAPerpOpe*nDimDistanceOpe;
				dlOpening=DimLine(ptDimPosOpe,vecOpSeg,-vecAPerpOpe);			
				dmOpening=Dim(dlOpening,ptDimLineArrayOrd,"<>","{<>}",_kDimDelta);
			}
			else
			{
				vecAPerpOpe=vecOpSeg.crossProduct(el.vecZ());
				ptDimPosOpe=ptDimOriginalPoint-vecAPerpOpe*nDimDistanceOpe;
				dlOpening=DimLine(ptDimPosOpe,vecOpSeg,-vecAPerpOpe);			
				dmOpening=Dim(dlOpening,ptDimLineArrayOrd,"<>","{<>}",_kDimDelta);
				dmOpening.setReadDirection(vecOpSeg);
			}	
			dmOpening.transformBy(ms2ps);
			dp.draw(dmOpening);
		}
	}
	
}
#End
#BeginThumbnail


#End
