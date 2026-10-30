// Mechanical import formatting only. Compile and run Detekt after applying.
import {readFileSync,writeFileSync,readdirSync} from 'node:fs';
import {join} from 'node:path';
const walk = dir => readdirSync(dir,{withFileTypes:true}).flatMap(row=>row.isDirectory()?walk(join(dir,row.name)):[join(dir,row.name)]);
const files = walk('androidApp/src').filter(path=>path.endsWith('.kt'));
const list = text => text.split(/\s+/).filter(Boolean);
const symbols = {
 'androidx.compose.foundation.layout':list('Arrangement Box BoxWithConstraints BoxScope Column ColumnScope Row RowScope Spacer PaddingValues WindowInsets WindowInsetsSides FlowRow FlowColumn ExperimentalLayoutApi fillMaxSize fillMaxWidth fillMaxHeight padding width height widthIn heightIn size sizeIn requiredSize requiredWidth requiredHeight defaultMinSize aspectRatio offset absoluteOffset wrapContentSize wrapContentWidth wrapContentHeight safeDrawingPadding safeContentPadding systemBarsPadding statusBarsPadding navigationBarsPadding imePadding windowInsetsPadding consumeWindowInsets asPaddingValues union exclude only safeDrawing safeContent systemBars navigationBars statusBars ime IntrinsicSize intrinsicSize'),
 'androidx.compose.runtime':list('Composable State MutableState remember rememberUpdatedState rememberCoroutineScope derivedStateOf mutableStateOf mutableIntStateOf mutableLongStateOf mutableFloatStateOf mutableDoubleStateOf mutableStateListOf mutableStateMapOf LaunchedEffect DisposableEffect SideEffect snapshotFlow key produceState collectAsState CompositionLocalProvider staticCompositionLocalOf compositionLocalOf SnapshotMutationPolicy DisposableEffectScope ProvidableCompositionLocal'),
 'androidx.compose.material3':list('Text Icon IconButton FilledIconButton FilledTonalIconButton IconToggleButton TextButton Button OutlinedButton FilledTonalButton ButtonDefaults IconButtonDefaults AssistChip SuggestionChip FilterChip InputChip AssistChipDefaults FilterChipDefaults Card ElevatedCard OutlinedCard CardDefaults Surface MaterialTheme AlertDialog BasicAlertDialog Scaffold ScaffoldDefaults TopAppBar CenterAlignedTopAppBar MediumTopAppBar LargeTopAppBar TopAppBarDefaults ExperimentalMaterial3Api HorizontalDivider VerticalDivider LinearProgressIndicator CircularProgressIndicator ProgressIndicatorDefaults Switch SwitchDefaults Checkbox CheckboxDefaults TriStateCheckbox RadioButton RadioButtonDefaults Slider RangeSlider SliderDefaults DropdownMenu DropdownMenuItem ExposedDropdownMenuBox ExposedDropdownMenuDefaults MenuAnchorType OutlinedTextField TextField TextFieldDefaults OutlinedTextFieldDefaults DatePickerDefaults DatePickerDialog DatePicker rememberDatePickerState SelectableDates SnackbarHostState SnackbarHost SnackbarDuration SnackbarResult rememberModalBottomSheetState ModalBottomSheet SheetState SheetValue TooltipBox PlainTooltip RichTooltip rememberTooltipState TooltipDefaults Badge BadgedBox ListItem ListItemDefaults NavigationBar NavigationBarItem NavigationBarDefaults NavigationBarItemDefaults TabRow PrimaryTabRow SecondaryTabRow Tab TabRowDefaults SegmentedButton SingleChoiceSegmentedButtonRow SegmentedButtonDefaults ColorScheme darkColorScheme lightColorScheme Typography Shapes LocalContentColor LocalTextStyle'),
 'kotlinx.coroutines':list('CoroutineScope SupervisorJob Job Dispatchers CancellationException launch async coroutineScope supervisorScope withContext delay cancel cancelChildren ensureActive isActive awaitAll yield'),
 'org.junit.Assert':list('assertEquals assertNotEquals assertTrue assertFalse assertNull assertNotNull assertSame assertNotSame assertArrayEquals fail assertThrows'),
};
symbols['androidx.compose.material3'].push('OutlinedIconButton');
for (const pkg of ['com.nash.skyos.model.chat','com.nash.skyos.ui.theme']) {
 const candidates = new Set();
 for (const path of files) {
  const source=readFileSync(path,'utf8');
  if(!source.includes('package '+pkg+'\n'))continue;
  for(const match of source.matchAll(/^(?:(?:data|sealed|enum|value|abstract|internal|open|annotation)\s+)*(?:class|interface|object|typealias)\s+(\w+)|^(?:internal\s+)?(?:suspend\s+)?fun\s+(?:[\w<>?.]+\.)?(\w+)\s*\(/gm)) candidates.add(match[1]||match[2]);
  for(const match of source.matchAll(/^(?:internal\s+)?(?:const\s+)?val\s+(\w+)/gm)) candidates.add(match[1]);
 }
 symbols[pkg]=[...candidates];
}
let changed=0;
for (const path of files) {
 const original=readFileSync(path,'utf8');
 const body=original.replace(/^import .*$/gm,'');
 const updated=original.replace(/^import ([\w.]+)\.\*\s*$/gm, (line,pkg)=>{
  let names;
  if(pkg==='androidx.compose.material.icons.filled') names=[...body.matchAll(/Icons\.(?:Default|Filled)\.(\w+)/g)].map(m=>m[1]);
  else if(symbols[pkg]) names=symbols[pkg].filter(name=>new RegExp('\\b'+name+'\\b').test(body));
  else throw Error('Unsupported wildcard package: '+pkg);
  if(pkg==='androidx.compose.runtime' && /\bby\b/.test(body)) names.push('getValue','setValue');
  if(!names.length)throw Error('No imports inferred for '+path+' '+pkg);
  return [...new Set(names)].sort().map(name=>'import '+pkg+'.'+name).join('\n');
 });
 if(updated!==original) {writeFileSync(path,updated);changed++;}
}
console.log('Mechanical explicit-import rewrite:',changed,'Kotlin files; no function bodies changed.');
