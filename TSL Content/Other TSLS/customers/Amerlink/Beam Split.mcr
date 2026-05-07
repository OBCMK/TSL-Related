#Version 7
#BeginDescription
v: 1.1 bugfix. Date: 30/Jan/2007 Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version. Date: 13/09/2006 Author: Alberto Jena (aj@hsb-cad.com)







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");

PropDouble dMaxLength (0, U(5000,192), T("Max Length:"));
PropDouble dOffset (1,U(600,24),T("Offset of the Cuts"));

if( _bOnInsert )
{
	showDialogOnce();
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}
	return;
}


//AutoMatic insertion---------------------------
//copy the list of selected entities,ssE, to a local array,ents 
//turn the selectet set into an array of beams
Beam ssBeams[0];
Beam lstBeams[0];
for (int i =0; i<_Beam.length(); i++)
{
	Beam bm = (Beam)_Beam[i];
	if (bm.dL()>dMaxLength)
		ssBeams.append(bm);
}

if (ssBeams.length()<1) { eraseInstance(); return;}

_Pt0=ssBeams[0].ptCen();

Beam bmUsed[0];
Beam listBeams[0];
for( int b = 0; b< ssBeams.length(); b++)
{
	Beam bmClose[0];
	listBeams= ssBeams;	//*1* array of listBFemale is equal to array of ssBeams
	Beam bmNew;			//*2*bmNew is a beam
	listBeams[b] = bmNew;	//*3*one element i is set to invalid beam bmNew.
	
	bmClose=ssBeams[b].filterBeamsCapsuleIntersect(listBeams);

	if (bmUsed.find(ssBeams[b])!=-1)
		continue;

	if (bmClose.length()>0)
	{
		int cont=1;
		bmUsed.append(ssBeams[b]);
		for (int i=0; i<bmClose.length(); i++)
		{
			if (bmUsed.find(bmClose[i])!=-1)
				continue;
			bmUsed.append(bmClose[i]);
			if (bmClose[i].vecX().isParallelTo(ssBeams[b].vecX()))
			{
				
				Point3d ptExtBm[]=ssBeams[b].envelopeBody().extremeVertices(ssBeams[b].vecX());
				Point3d ptExtBmClos[]=bmClose[i].envelopeBody().extremeVertices(ssBeams[b].vecX());
				if (abs(ssBeams[b].vecX().dotProduct(ptExtBm[0]-ptExtBmClos[0]))>=dOffset || abs(ssBeams[b].vecX().dotProduct(ptExtBm[ptExtBm.length()-1]-ptExtBmClos[0]))>=dOffset)
				{
					double dBLen=bmClose[i].solidLength();
					dBLen=dBLen-dOffset;
					if (dBLen>dMaxLength)
					{
						Point3d ptExt[]=bmClose[i].envelopeBody().extremeVertices(bmClose[i].vecX());
						double nBeamHLen=dBLen;
						int numberOfSplits=nBeamHLen / dMaxLength;
						Line ln (bmClose[i].ptCen(), bmClose[i].vecX());
						Beam BRes=bmClose[i];
						Beam BRes1;
						for (int j=1; j<=numberOfSplits; j++)
						{
							Point3d ptCut = ptExt[0]+bmClose[i].vecX()*dMaxLength*j-bmClose[i].vecX()*(dOffset*cont);//AJ
							ptCut = ln.closestPointTo(ptCut);
							BRes1=BRes.dbSplit(ptCut,ptCut);
							BRes=BRes1;
						}
					}
					cont++;
				}
			}
			else
			{
				double dBLen=bmClose[i].solidLength();
				if (dBLen>dMaxLength)
				{
					Point3d ptExt[]=bmClose[i].envelopeBody().extremeVertices(bmClose[i].vecX());
					double nBeamHLen=dBLen;
					int numberOfSplits=nBeamHLen / dMaxLength;
					Line ln (bmClose[i].ptCen(), bmClose[i].vecX());
					Beam BRes=bmClose[i];
					Beam BRes1;
					for (int j=1; j<=numberOfSplits; j++)
					{
						Point3d ptCut = ptExt[0]+bmClose[i].vecX()*dMaxLength*j;
						ptCut = ln.closestPointTo(ptCut);
						BRes1=BRes.dbSplit(ptCut,ptCut);
						BRes=BRes1;
					}
				}
			}
		}
		double dBLen=ssBeams[b].solidLength();
		if (dBLen>dMaxLength)
		{
			Point3d ptExt[]=ssBeams[b].envelopeBody().extremeVertices(ssBeams[b].vecX());
			ssBeams[b].ptCen().vis(2);
			ssBeams[b].vecX().vis(ssBeams[b].ptCen(),2);
			double nBeamHLen=dBLen;
			int numberOfSplits=nBeamHLen / dMaxLength;
			Line ln (ssBeams[b].ptCen(), ssBeams[b].vecX());
			Beam BRes=ssBeams[b];
			Beam BRes1;
			for (int j=1; j<=numberOfSplits; j++)
			{
				Point3d ptCut = ptExt[0]+ssBeams[b].vecX()*dMaxLength*j;
				ptCut = ln.closestPointTo(ptCut);
				BRes1=BRes.dbSplit(ptCut,ptCut);
				BRes=BRes1;
			}
		}
	}
	else
	{
		bmUsed.append(ssBeams[b]);
		double dBLen=ssBeams[b].solidLength();
		if (dBLen>dMaxLength)
		{
			Point3d ptExt[]=ssBeams[b].envelopeBody().extremeVertices(ssBeams[b].vecX());
			ssBeams[b].ptCen().vis(2);
			ssBeams[b].vecX().vis(ssBeams[b].ptCen(),2);
			double nBeamHLen=dBLen;
			int numberOfSplits=nBeamHLen / dMaxLength;
			Line ln (ssBeams[b].ptCen(), ssBeams[b].vecX());
			Beam BRes=ssBeams[b];
			Beam BRes1;
			for (int j=1; j<=numberOfSplits; j++)
			{
				Point3d ptCut = ptExt[0]+ssBeams[b].vecX()*dMaxLength*j;
				ptCut = ln.closestPointTo(ptCut);
				BRes1=BRes.dbSplit(ptCut,ptCut);
				BRes=BRes1;
			}
		}
	}
}

eraseInstance();




#End
#BeginThumbnail





#End
