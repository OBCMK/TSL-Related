#Version 7
#BeginDescription
v:1.0: initial version (29/Ag/2006) 
Author: Santiago Ramírez (sr@hsb-cad.com)

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(13/Sep/2006) 
version 1.1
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

//v:1.0: initial version (29/Ag/2006) 
//Author: Santiago Ramírez (sr@hsb-cad.com)

//Modified by: Santiago Ramírez (sr@hsb-cad.com)
//date:(13/Sep/2006) 
//version 1.1

U(1,"mm");
PropString strPatternName (0,"NET", T("|Pattern Name|"));
PropDouble dScale1 (0,U(10),T("|Pattern Scale|"));

PropInt nColor (0,-1,T("|Color|"));


if(_bOnInsert)
{
	_Beam.append(getBeam(T("Select  male beam")));
		
	//_Pt0 = getPoint(T("select insertion point"));
	showDialog();
	return;
}

//if(!_bOnDbCreated)
//{
//	eraseInstance();
//	return;
//}
Element el ;

	if(_Beam.length()==0)
	{
		eraseInstance();
		return;
	}

	for(int i=0;i<_Beam.length();i++)
	{
		int flag=0;
		el =_Beam[i].element();
	
		if(el.bIsValid())
			flag=1;
		else
		{
			eraseInstance();
			return;
		}
	
		
		if(flag==1)
		{
			_Beam[i].assignToElementGroup(el,TRUE,0,'T');
	
			_Pt0=_Beam[i].ptCen();
		
			Plane pnAux1(_Pt0,_Beam[i].vecY());
			Plane pnAux2(_Pt0,_Beam[i].vecZ());
	
			Body bdSh =_Beam[i].realBody();
			//bdbmEx2.vis(1);
						
			PlaneProfile PnprOrg1 =bdSh .shadowProfile(pnAux1);
			PlaneProfile PnprOrg2 =bdSh .shadowProfile(pnAux2);
	
			
			Hatch hatchInfo(strPatternName,dScale1);
					
			Display dp(nColor);
			dp.draw(PnprOrg1 , hatchInfo); // draw hatched inner of profile
			dp.draw(PnprOrg2 , hatchInfo); // draw hatched inner of profile
		}
	}
assignToElementGroup(el,TRUE,0,'T');

#End
#BeginThumbnail

#End
