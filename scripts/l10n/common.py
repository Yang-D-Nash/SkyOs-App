# Gemeinsame Bausteine der Übersetzungs-Pipeline (siehe scripts/l10n/README.md). Nur Dateien, kein Netzwerk.
import os,re
root=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))+'/'
WORK=os.environ.get('L10N_WORK',root+'tmp/l10n-work')
LANGS=['es','fr','it','ja','nl','pl','pt','tr']
IOS=root+'Skydown App/%s.lproj/Localizable.strings'
AND=root+'androidApp/src/main/res/values%s/strings.xml'
iosrx=re.compile(r'^"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;',re.M)
andrx=re.compile(r'<string name="([^"]+)"([^>]*)>(.*?)</string>',re.S)
TOK=re.compile(r'%(?:\d+\$)?[-+0#]*\d*(?:\.\d+)?(?:ll|l|h)?[@sdfiuxXc%]')
def ios_kv(l): return dict(iosrx.findall(open(IOS%l).read()))
def and_kv(l):
    p=AND%('' if l=='en' else '-'+l)
    try: return {k:(a,v) for k,a,v in andrx.findall(open(p).read())}
    except FileNotFoundError: return {}
def ios_plain(v): return re.sub(r'\\(["\\])',r'\1',v)
def ios_esc(t): t=t.replace('\n','\\n'); return t.replace('\\','\\\\').replace('"','\\"').replace('\\\\n','\\n')
def and_plain(v):
    v=v.replace('\\u0020',' ').replace("\\'","'").replace('\\"','"').replace('&lt;','<').replace('&gt;','>').replace('&amp;','&')
    if v[:2] in ('\\@','\\?'): v=v[1:]
    return v
def and_esc(t):
    t=t.replace('\n','\\n')
    t=re.sub(r'&(?!#\d+;|#x[0-9a-fA-F]+;|[a-zA-Z]+;)','&amp;',t).replace('<','&lt;').replace("'","\\'").replace('"','\\"')
    if t[:1] in '@?': t='\\'+t
    if t.endswith(' '): t=t[:-1]+'\\u0020'
    if t.startswith(' '): t='\\u0020'+t[1:]
    return t
def neutral(text,formatted=True):
    if not formatted: return text,[]
    toks=[]
    def f(m): toks.append(m.group(0)); return '⟦%d⟧'%(len(toks)-1)
    return TOK.sub(f,text),toks
def restore(tr,toks):
    return re.sub(r'⟦(\d+)⟧',lambda m:toks[int(m.group(1))],tr)
