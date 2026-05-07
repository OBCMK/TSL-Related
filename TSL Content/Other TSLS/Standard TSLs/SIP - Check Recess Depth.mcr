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
Unit(1,"mm");
PropDouble dMinDepth(0,U(49.5),"Enter Minimum depth");
PropDouble dMaxDepth(1,U(50.5),"Enter Maximum depth");
if (_bOnDbCreated) {setPropValuesFromCatalog(_kExecuteKey);}
if (_bOnInsert) {
	if(_kExecuteKey==""){showDialogOnce();}
	//Select Elements
	PrEntity ssE1("Select SIP Elements)",Element());

	if (ssE1.go()) { 
		Entity ents[0];
    		ents = ssE1.set(); 
    		for (int i=0; i<ents.length(); i++) { 
			 Element el = (Element)ents[i];   
			if (el.bIsValid()) 
			{ 
				 _Element.append(el);  
			}		
		}
	}

	return;
}

for(int x=0;x<_Element.length();x++)
{
	Element el=_Element[x];
	Sip sipAll[]=el.sip();
	for(int i=0;i<sipAll.length();i++)
	{
		Sip sipCurr=sipAll[i];			

		SipEdge edgAll[]=sipCurr.sipEdges();
		for(int j=0;j<edgAll.length();j++)
		{
			SipEdge edgCurr=edgAll[j];
			//Get recess depth
			double dDepth=edgCurr.dRecessDepth();
			if (dDepth==U(0)) continue;
			if(dDepth<dMinDepth || dDepth>dMaxDepth)
			{
				String sElement=el.number();
				String sPanelLabel=sipCurr.label();
				String sPanelSubLabel=sipCurr.subLabel();
				reportNotice("Element "+sElement+" Panel "+sPanelLabel+sPanelSubLabel+" has and edge with depth="+dDepth+"\n");
			}
		}
	}

}


eraseInstance();
return;



#End
#BeginThumbnail



#End
