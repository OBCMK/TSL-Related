#Version 7
#BeginDescription
v:1.0: initial version (05/Jan/2007) 
Author: Santiago Ramírez (sr@hsb-cad.com)
comments :   Very top Beams sould  have Beam Code       "A" ;
                     Top Beams sould  have Beam Code             "B" ;
                     Bottom Beams sould  have Beam Code        "C";
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"inch");

//PropDouble dLenMax(0, U(90), T("Horizontal Top Length Max"));
//PropDouble dLenHorBot(1, U(100), T("Horizontal Bottom Length Max"));
PropDouble dLenMax(0, U(192), T("Max Length:"));
PropDouble dLenMin (1, U(32), T("Min Length:"));

if( _bOnInsert ){
	showDialogOnce();
	PrEntity ssE(T("Select elements"),Element());
	if( ssE.go() ){
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (Element)elem[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
	return;
}
	
if( _Element.length() == 0 ){ eraseInstance(); return; }

_Pt0= _Element[0].ptOrg();

// draw something
Display dp(1);
LineSeg seg(_Pt0, _Pt0-_Element[0].vecX()*U(10)-_Element[0].vecY()*U(10));
dp.draw(seg);
	
double nMaxLen=dLenMax;
double nMinLen=dLenMin;

for (int k=0; k<_Element.length(); k++)
{
	
	Element el = _Element[k];
      
//element vectors
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();

	if(el.beam().length()<1)
		return;

	Beam arBmHor[] = el.beam(); // beams of the elemnt
	
	//saving  beams/////	
	Beam bmTop[0];
	Beam bmVeryTop[0];
	Beam bmBott[0];
	////////////////////////////////
	
	
	for (int i=0; i<arBmHor.length(); i++)
	{
		//obtain beam code for each beam of the array
		String sBmCode=arBmHor[i].name("beamcode").token(0);
		sBmCode.makeUpper();
		
		//very top plate beams
		if(sBmCode=="A")
		{
			bmVeryTop.append(arBmHor[i]);
		}
		//top plate beams
		if(sBmCode=="B")
		{
			bmTop.append(arBmHor[i]);
		}
		//bottom plate beams
		if(sBmCode=="C" )
		{
			bmBott.append(arBmHor[i]);
		}
	}
            //////////////********VERY TOP PLATE
	
	// vertical beams at the element
	Beam bmPerp[]=vx.filterBeamsPerpendicularSort(el.beam());
	
	//veryTop vs Vertical Beam T Connection  
	for(int v=0;v<bmVeryTop.length();v++)
	{	
		Point3d ptVTCut[0];    //split points in the VTop p beam selected
		Point3d ptIntersectVeryTop[0];  // intersection points with vertical beams

		//X direction beam selected
		Vector3d BmvecX=bmVeryTop[v].vecX();
		if(BmvecX.dotProduct(vx)<0)
		{
			BmvecX=-BmvecX;
		}
		double dVtopL=bmVeryTop[v].dL();       //very top length
		Point3d ptBmVtOrg=bmVeryTop[v].ptCen()-BmvecX*dVtopL*.5;
		ptBmVtOrg.vis(3);		
		Line lnVT(bmVeryTop[v].ptCen(),bmVeryTop[v].vecX());  //very top central line
		
				
		for(int p=0;p<bmPerp.length();p++)
		{
			if(bmPerp[p].hasTConnection(bmVeryTop[v],U(10),1)==1)
			{
				Line lnPerpAux(bmPerp[p].ptCen(),bmPerp[p].vecX()); // central line  Vertical beam
				ptIntersectVeryTop.append(lnVT.closestPointTo(lnPerpAux));  // intersection point Very top  vs  Vertical beam
			}																         // append array points intersection
		}
		
		for (int h=0;h<ptIntersectVeryTop.length();h++)
		{
			ptIntersectVeryTop[h].vis(h);      //visualize the  intesection  points with vertical beams
		}
		
		Point3d ptOrAux=ptBmVtOrg;  //the 
		for(int pv=0;pv<ptIntersectVeryTop.length();pv++)
		{
			if(  (ptIntersectVeryTop[pv]-ptOrAux).length()<dLenMax)  // finding the intersection point with the vertical beams that
			{															// will be the closer at the max length in the OPM
					continue;
			}
			else
			{
				ptVTCut.append(ptIntersectVeryTop[pv-1]);  //obtain the closest at the left side
				ptOrAux=ptIntersectVeryTop[pv-1];              //this will be the next ptOrg for the new beam
				ptIntersectVeryTop.removeAt(pv-1);
				ptOrAux.vis(0);
			}
		}
		/////SPLITING BEAM
		if(ptVTCut.length()>0)
		{
			Beam bmRes=bmVeryTop[v];
			for(int nSV=0;nSV<ptVTCut.length();nSV++)  // points will be the origin and end point
			{
				Beam bmSpVt=bmRes.dbSplit(ptVTCut[nSV],ptVTCut[nSV]);
				bmRes=bmSpVt;
			      bmRes.assignToElementGroup(el,TRUE,0,'E');
			}
		}
	}
	
	//The logic for intersection points is the same for top and bottom plates 
	
	////***********TOP PLATE
	
	//Top vs Vertical beam  T Connection  
	for(int t=0;t<bmTop.length();t++)
	{	
		Point3d ptTCut[0];
		Point3d ptIntersectTop[0];
		//X direction beam selected
		Vector3d BmvecX=bmTop[t].vecX();
		if(BmvecX.dotProduct(vx)<0)
		{
			BmvecX=-BmvecX;
		}
		double dTopL=bmTop[t].dL();       //top length
		Point3d ptBmTOrg=bmTop[t].ptCen()-BmvecX*dTopL*.5;
		ptBmTOrg.vis(3);		
		
		Line lnT(bmTop[t].ptCen(),bmTop[t].vecX());  //top central line
		
		for(int p=0;p<bmPerp.length();p++)
		{
			if(bmPerp[p].hasTConnection(bmTop[t],U(1),1)==1)
			{
				Line lnPerpAux(bmPerp[p].ptCen(),bmPerp[p].vecX()); // central line  Vertical beam
				ptIntersectTop.append(lnT.closestPointTo(lnPerpAux));  // intersection point  top  vs  Vertical beam
			}																         // append array points intersection
		}
		for (int h=0;h<ptIntersectTop.length();h++)
		{
			ptIntersectTop[h].vis(h);
		}
		
		Point3d ptOrAux=ptBmTOrg;
		for(int pt=0;pt<ptIntersectTop.length();pt++)
		{
			if(  (ptIntersectTop[pt]-ptOrAux).length()<dLenMax)
			{
					continue;
			}
			else
			{
				Point3d ptMaxLen=ptIntersectTop[pt-1];  //this point is located above split point for the very top plate  (should be removed a Mini distance OPM)
				int nIndex=pt-1;
				
				for(int f=nIndex;f>0;f--)
				{
					if(   abs(  (ptMaxLen-ptIntersectTop[f]).length())<dLenMin )
					{
						continue;
					}
					else
					{
						ptTCut.append(ptIntersectTop[f]); //this point is the closer (min dist OPM) so the cut point is moved for the Top plate
						ptOrAux=ptIntersectTop[f];           //and will be the cut point for the top plates
						ptIntersectTop.removeAt(f);
						ptOrAux.vis(0);
						 break;
					}
				}
			}
		}
		/////SPLITING BEAM
		if(ptTCut.length()>0)
		{
			Beam bmRes=bmTop[t];
			for(int nST=0;nST<ptTCut.length();nST++)
			{
				Beam bmSpTop=bmRes.dbSplit(ptTCut[nST],ptTCut[nST]);
				bmRes=bmSpTop;
			    bmRes.assignToElementGroup(el,TRUE,0,'E');
			}
		}
	}
	
	
	///////////////**********BOTTOM PLATE
	
	//Bottom vs Vertical beam  T Connection  
	for(int b=0;b<bmBott.length();b++)
	{	
		Point3d ptBCut[0];
		Point3d ptIntersectBott[0];

		//X direction beam selected
		Vector3d BmvecX=bmBott[b].vecX();
		if(BmvecX.dotProduct(vx)<0)
		{
			BmvecX=-BmvecX;
		}
		double dBottL=bmBott[b].dL();       //very top length
		Point3d ptBmBtOrg=bmBott[b].ptCen()-BmvecX*dBottL*.5;
		ptBmBtOrg.vis(3);		
		Line lnBt(bmBott[b].ptCen(),bmBott[b].vecX());  //very top central line

		for(int p=0;p<bmPerp.length();p++)
		{
			if(bmPerp[p].hasTConnection(bmBott[b],U(1),1)==1)
			{
				Line lnPerpAux(bmPerp[p].ptCen(),bmPerp[p].vecX()); // central line  Vertical beam
				ptIntersectBott.append(lnBt.closestPointTo(lnPerpAux));  // intersection point  Bottom  vs  Vertical beam
			}																         // append array points intersection
		}
		
		for (int h=0;h<ptIntersectBott.length();h++)
		{
			ptIntersectBott[h].vis(h);
		}
		
		Point3d ptOrAux=ptBmBtOrg;
		for(int pb=0;pb<ptIntersectBott.length();pb++)
		{
			if(  (ptIntersectBott[pb]-ptOrAux).length()<dLenMax)
			{
					continue;
			}
			else
			{
				ptBCut.append(ptIntersectBott[pb-1]);
				ptOrAux=ptIntersectBott[pb-1];
				ptIntersectBott.removeAt(pb-1);
				ptOrAux.vis(0);
			}
		}
		if(ptBCut.length()>0)
		{
			Beam bmRes=bmBott[b];
			for(int nSB=0;nSB<ptBCut.length();nSB++)
			{
				Beam bmSpBott=bmRes.dbSplit(ptBCut[nSB],ptBCut[nSB]);
				bmRes=bmSpBott;
			     bmRes.assignToElementGroup(el,TRUE,0,'E');
			}
		}
	}
	eraseInstance();
}
#End
#BeginThumbnail


#End
