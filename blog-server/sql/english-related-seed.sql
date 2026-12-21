-- 博观 · 英语词族（家族词汇）预置数据（2026-12-21）
-- 来源：考研英语 5500 词族清单（633 组 / 1443 个词 / 2098 条关联，每词挂同族其余全部单词，双向）。
-- 前置条件：已执行 english-related.sql（english_word_related 表已存在）。
-- 可重复执行：INSERT IGNORE + 唯一键 (word_id, related_id)，只补缺失关联，不删除已有数据、不改单词内容。
-- 按拼写从 english_word 解析 id；词库中不存在的词自动跳过。

-- 1. complex 家族（6 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('complex','complain','complaint','complicate','complicated','complication')
WHERE a.spelling IN ('complex','complain','complaint','complicate','complicated','complication') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'complex','complain','complaint','complicate','complicated','complication'), FIELD(b.spelling, 'complex','complain','complaint','complicate','complicated','complication');

-- 2. succeed 家族（6 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('succeed','success','successor','successful','succession','successive')
WHERE a.spelling IN ('succeed','success','successor','successful','succession','successive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'succeed','success','successor','successful','succession','successive'), FIELD(b.spelling, 'succeed','success','successor','successful','succession','successive');

-- 3. compose 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('compose','compound','component','composite','composition')
WHERE a.spelling IN ('compose','compound','component','composite','composition') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'compose','compound','component','composite','composition'), FIELD(b.spelling, 'compose','compound','component','composite','composition');

-- 4. construct 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('construct','constitute','constituent','constitution','construction')
WHERE a.spelling IN ('construct','constitute','constituent','constitution','construction') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'construct','constitute','constituent','constitution','construction'), FIELD(b.spelling, 'construct','constitute','constituent','constitution','construction');

-- 5. except 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('except','excess','exception','excessive','exceptional')
WHERE a.spelling IN ('except','excess','exception','excessive','exceptional') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'except','excess','exception','excessive','exceptional'), FIELD(b.spelling, 'except','excess','exception','excessive','exceptional');

-- 6. image 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('image','imagine','imaginary','imagination','imaginative')
WHERE a.spelling IN ('image','imagine','imaginary','imagination','imaginative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'image','imagine','imaginary','imagination','imaginative'), FIELD(b.spelling, 'image','imagine','imaginary','imagination','imaginative');

-- 7. organ 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('organ','organic','organism','organize','organization')
WHERE a.spelling IN ('organ','organic','organism','organize','organization') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'organ','organic','organism','organize','organization'), FIELD(b.spelling, 'organ','organic','organism','organize','organization');

-- 8. practice 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('practice','practise','practical','practically','practitioner')
WHERE a.spelling IN ('practice','practise','practical','practically','practitioner') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'practice','practise','practical','practically','practitioner'), FIELD(b.spelling, 'practice','practise','practical','practically','practitioner');

-- 9. produce 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('produce','product','production','productive','productivity')
WHERE a.spelling IN ('produce','product','production','productive','productivity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'produce','product','production','productive','productivity'), FIELD(b.spelling, 'produce','product','production','productive','productivity');

-- 10. relate 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('relate','relation','relative','relativity','relationship')
WHERE a.spelling IN ('relate','relation','relative','relativity','relationship') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'relate','relation','relative','relativity','relationship'), FIELD(b.spelling, 'relate','relation','relative','relativity','relationship');

-- 11. social 家族（5 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('social','society','sociable','socialism','sociology')
WHERE a.spelling IN ('social','society','sociable','socialism','sociology') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'social','society','sociable','socialism','sociology'), FIELD(b.spelling, 'social','society','sociable','socialism','sociology');

-- 12. apply 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('apply','appliance','applicable','application')
WHERE a.spelling IN ('apply','appliance','applicable','application') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'apply','appliance','applicable','application'), FIELD(b.spelling, 'apply','appliance','applicable','application');

-- 13. artist 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('artist','artistic','articulate','artificial')
WHERE a.spelling IN ('artist','artistic','articulate','artificial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'artist','artistic','articulate','artificial'), FIELD(b.spelling, 'artist','artistic','articulate','artificial');

-- 14. attend 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('attend','attendant','attention','attendance')
WHERE a.spelling IN ('attend','attendant','attention','attendance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'attend','attendant','attention','attendance'), FIELD(b.spelling, 'attend','attendant','attention','attendance');

-- 15. compare 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('compare','comparable','comparison','comparative')
WHERE a.spelling IN ('compare','comparable','comparison','comparative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'compare','comparable','comparison','comparative'), FIELD(b.spelling, 'compare','comparable','comparison','comparative');

-- 16. compete 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('compete','competent','competition','competitive')
WHERE a.spelling IN ('compete','competent','competition','competitive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'compete','competent','competition','competitive'), FIELD(b.spelling, 'compete','competent','competition','competitive');

-- 17. consider 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('consider','considerate','considerable','consideration')
WHERE a.spelling IN ('consider','considerate','considerable','consideration') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'consider','considerate','considerable','consideration'), FIELD(b.spelling, 'consider','considerate','considerable','consideration');

-- 18. correspond 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('correspond','correspondent','corresponding','correspondence')
WHERE a.spelling IN ('correspond','correspondent','corresponding','correspondence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'correspond','correspondent','corresponding','correspondence'), FIELD(b.spelling, 'correspond','correspondent','corresponding','correspondence');

-- 19. critic 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('critic','critical','criticism','criticize')
WHERE a.spelling IN ('critic','critical','criticism','criticize') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'critic','critical','criticism','criticize'), FIELD(b.spelling, 'critic','critical','criticism','criticize');

-- 20. differ 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('differ','different','difference','differentiate')
WHERE a.spelling IN ('differ','different','difference','differentiate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'differ','different','difference','differentiate'), FIELD(b.spelling, 'differ','different','difference','differentiate');

-- 21. economy 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('economy','economic','economics','economical')
WHERE a.spelling IN ('economy','economic','economics','economical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'economy','economic','economics','economical'), FIELD(b.spelling, 'economy','economic','economics','economical');

-- 22. electric 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('electric','electrical','electrician','electricity')
WHERE a.spelling IN ('electric','electrical','electrician','electricity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'electric','electrical','electrician','electricity'), FIELD(b.spelling, 'electric','electrical','electrician','electricity');

-- 23. expend 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('expend','expense','expensive','expenditure')
WHERE a.spelling IN ('expend','expense','expensive','expenditure') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'expend','expense','expensive','expenditure'), FIELD(b.spelling, 'expend','expense','expensive','expenditure');

-- 24. history 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('history','historic','historian','historical')
WHERE a.spelling IN ('history','historic','historian','historical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'history','historic','historian','historical'), FIELD(b.spelling, 'history','historic','historian','historical');

-- 25. intelligent 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('intelligent','intellectual','intelligence','intelligible')
WHERE a.spelling IN ('intelligent','intellectual','intelligence','intelligible') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'intelligent','intellectual','intelligence','intelligible'), FIELD(b.spelling, 'intelligent','intellectual','intelligence','intelligible');

-- 26. interfere 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('interfere','interrupt','intervene','interference')
WHERE a.spelling IN ('interfere','interrupt','intervene','interference') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'interfere','interrupt','intervene','interference'), FIELD(b.spelling, 'interfere','interrupt','intervene','interference');

-- 27. north 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('north','northern','northeast','northwest')
WHERE a.spelling IN ('north','northern','northeast','northwest') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'north','northern','northeast','northwest'), FIELD(b.spelling, 'north','northern','northeast','northwest');

-- 28. operate 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('operate','operator','operation','operational')
WHERE a.spelling IN ('operate','operator','operation','operational') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'operate','operator','operation','operational'), FIELD(b.spelling, 'operate','operator','operation','operational');

-- 29. perfect 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('perfect','perform','perfection','performance')
WHERE a.spelling IN ('perfect','perform','perfection','performance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'perfect','perform','perfection','performance'), FIELD(b.spelling, 'perfect','perform','perfection','performance');

-- 30. physics 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('physics','physical','physicist','physiological')
WHERE a.spelling IN ('physics','physical','physicist','physiological') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'physics','physical','physicist','physiological'), FIELD(b.spelling, 'physics','physical','physicist','physiological');

-- 31. simple 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('simple','simply','simplify','simplicity')
WHERE a.spelling IN ('simple','simply','simplify','simplicity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'simple','simply','simplify','simplicity'), FIELD(b.spelling, 'simple','simply','simplify','simplicity');

-- 32. south 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('south','southern','southeast','southwest')
WHERE a.spelling IN ('south','southern','southeast','southwest') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'south','southern','southeast','southwest'), FIELD(b.spelling, 'south','southern','southeast','southwest');

-- 33. super 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('super','superb','superior','supermarket')
WHERE a.spelling IN ('super','superb','superior','supermarket') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'super','superb','superior','supermarket'), FIELD(b.spelling, 'super','superb','superior','supermarket');

-- 34. technical 家族（4 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('technical','technique','technician','technology')
WHERE a.spelling IN ('technical','technique','technician','technology') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'technical','technique','technician','technology'), FIELD(b.spelling, 'technical','technique','technician','technology');

-- 35. agree 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('agree','agreeable','agreement')
WHERE a.spelling IN ('agree','agreeable','agreement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'agree','agreeable','agreement'), FIELD(b.spelling, 'agree','agreeable','agreement');

-- 36. analyse 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('analyse','analysis','analytic')
WHERE a.spelling IN ('analyse','analysis','analytic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'analyse','analysis','analytic'), FIELD(b.spelling, 'analyse','analysis','analytic');

-- 37. assist 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('assist','assistant','assistance')
WHERE a.spelling IN ('assist','assistant','assistance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'assist','assistant','assistance'), FIELD(b.spelling, 'assist','assistant','assistance');

-- 38. bath 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('bath','bathe','bathroom')
WHERE a.spelling IN ('bath','bathe','bathroom') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'bath','bathe','bathroom'), FIELD(b.spelling, 'bath','bathe','bathroom');

-- 39. character 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('character','characterize','characteristic')
WHERE a.spelling IN ('character','characterize','characteristic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'character','characterize','characteristic'), FIELD(b.spelling, 'character','characterize','characteristic');

-- 40. chemist 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('chemist','chemical','chemistry')
WHERE a.spelling IN ('chemist','chemical','chemistry') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'chemist','chemical','chemistry'), FIELD(b.spelling, 'chemist','chemical','chemistry');

-- 41. collect 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('collect','collection','collective')
WHERE a.spelling IN ('collect','collection','collective') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'collect','collection','collective'), FIELD(b.spelling, 'collect','collection','collective');

-- 42. common 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('common','commonplace','commonwealth')
WHERE a.spelling IN ('common','commonplace','commonwealth') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'common','commonplace','commonwealth'), FIELD(b.spelling, 'common','commonplace','commonwealth');

-- 43. comprise 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('comprise','comprehend','comprehension')
WHERE a.spelling IN ('comprise','comprehend','comprehension') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'comprise','comprehend','comprehension'), FIELD(b.spelling, 'comprise','comprehend','comprehension');

-- 44. concede 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('concede','conclude','conclusion')
WHERE a.spelling IN ('concede','conclude','conclusion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'concede','conclude','conclusion'), FIELD(b.spelling, 'concede','conclude','conclusion');

-- 45. confident 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('confident','confidence','confidential')
WHERE a.spelling IN ('confident','confidence','confidential') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'confident','confidence','confidential'), FIELD(b.spelling, 'confident','confidence','confidential');

-- 46. continue 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('continue','continual','continuous')
WHERE a.spelling IN ('continue','continual','continuous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'continue','continual','continuous'), FIELD(b.spelling, 'continue','continual','continuous');

-- 47. contrary 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('contrary','contradict','contradiction')
WHERE a.spelling IN ('contrary','contradict','contradiction') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'contrary','contradict','contradiction'), FIELD(b.spelling, 'contrary','contradict','contradiction');

-- 48. decide 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('decide','decision','decisive')
WHERE a.spelling IN ('decide','decision','decisive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'decide','decision','decisive'), FIELD(b.spelling, 'decide','decision','decisive');

-- 49. despair 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('despair','despite','desperate')
WHERE a.spelling IN ('despair','despite','desperate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'despair','despite','desperate'), FIELD(b.spelling, 'despair','despite','desperate');

-- 50. direct 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('direct','directly','director')
WHERE a.spelling IN ('direct','directly','director') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'direct','directly','director'), FIELD(b.spelling, 'direct','directly','director');

-- 51. edit 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('edit','editor','editorial')
WHERE a.spelling IN ('edit','editor','editorial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'edit','editor','editorial'), FIELD(b.spelling, 'edit','editor','editorial');

-- 52. employ 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('employ','employer','employment')
WHERE a.spelling IN ('employ','employer','employment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'employ','employer','employment'), FIELD(b.spelling, 'employ','employer','employment');

-- 53. equal 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('equal','equality','equation')
WHERE a.spelling IN ('equal','equality','equation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'equal','equality','equation'), FIELD(b.spelling, 'equal','equality','equation');

-- 54. excite 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('excite','exciting','excitement')
WHERE a.spelling IN ('excite','exciting','excitement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'excite','exciting','excitement'), FIELD(b.spelling, 'excite','exciting','excitement');

-- 55. expert 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('expert','expertise','experience')
WHERE a.spelling IN ('expert','expertise','experience') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'expert','expertise','experience'), FIELD(b.spelling, 'expert','expertise','experience');

-- 56. explode 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('explode','explosion','explosive')
WHERE a.spelling IN ('explode','explosion','explosive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'explode','explosion','explosive'), FIELD(b.spelling, 'explode','explosion','explosive');

-- 57. favor 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('favor','favorite','favorable')
WHERE a.spelling IN ('favor','favorite','favorable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'favor','favorite','favorable'), FIELD(b.spelling, 'favor','favorite','favorable');

-- 58. form 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('form','formal','formation')
WHERE a.spelling IN ('form','formal','formation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'form','formal','formation'), FIELD(b.spelling, 'form','formal','formation');

-- 59. format 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('format','formula','formulate')
WHERE a.spelling IN ('format','formula','formulate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'format','formula','formulate'), FIELD(b.spelling, 'format','formula','formulate');

-- 60. generate 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('generate','generator','generation')
WHERE a.spelling IN ('generate','generator','generation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'generate','generator','generation'), FIELD(b.spelling, 'generate','generator','generation');

-- 61. govern 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('govern','governor','government')
WHERE a.spelling IN ('govern','governor','government') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'govern','governor','government'), FIELD(b.spelling, 'govern','governor','government');

-- 62. grow 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('grow','growth','grown-up')
WHERE a.spelling IN ('grow','growth','grown-up') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'grow','growth','grown-up'), FIELD(b.spelling, 'grow','growth','grown-up');

-- 63. guide 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('guide','guidance','guideline')
WHERE a.spelling IN ('guide','guidance','guideline') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'guide','guidance','guideline'), FIELD(b.spelling, 'guide','guidance','guideline');

-- 64. hero 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('hero','heroic','heroine')
WHERE a.spelling IN ('hero','heroic','heroine') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'hero','heroic','heroine'), FIELD(b.spelling, 'hero','heroic','heroine');

-- 65. high 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('high','highly','highland')
WHERE a.spelling IN ('high','highly','highland') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'high','highly','highland'), FIELD(b.spelling, 'high','highly','highland');

-- 66. illuminate 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('illuminate','illustrate','illustration')
WHERE a.spelling IN ('illuminate','illustrate','illustration') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'illuminate','illustrate','illustration'), FIELD(b.spelling, 'illuminate','illustrate','illustration');

-- 67. impress 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('impress','impression','impressive')
WHERE a.spelling IN ('impress','impression','impressive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'impress','impression','impressive'), FIELD(b.spelling, 'impress','impression','impressive');

-- 68. indicate 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('indicate','indication','indicative')
WHERE a.spelling IN ('indicate','indication','indicative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'indicate','indication','indicative'), FIELD(b.spelling, 'indicate','indication','indicative');

-- 69. industry 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('industry','industrial','industrialize')
WHERE a.spelling IN ('industry','industrial','industrialize') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'industry','industrial','industrialize'), FIELD(b.spelling, 'industry','industrial','industrialize');

-- 70. install 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('install','installment','installation')
WHERE a.spelling IN ('install','installment','installation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'install','installment','installation'), FIELD(b.spelling, 'install','installment','installation');

-- 71. integral 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('integral','integrate','integrity')
WHERE a.spelling IN ('integral','integrate','integrity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'integral','integrate','integrity'), FIELD(b.spelling, 'integral','integrate','integrity');

-- 72. intense 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('intense','intensity','intensive')
WHERE a.spelling IN ('intense','intensity','intensive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'intense','intensity','intensive'), FIELD(b.spelling, 'intense','intensity','intensive');

-- 73. lead 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('lead','leading','leadership')
WHERE a.spelling IN ('lead','leading','leadership') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'lead','leading','leadership'), FIELD(b.spelling, 'lead','leading','leadership');

-- 74. learn 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('learn','learned','learning')
WHERE a.spelling IN ('learn','learned','learning') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'learn','learned','learning'), FIELD(b.spelling, 'learn','learned','learning');

-- 75. limit 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('limit','limited','limitation')
WHERE a.spelling IN ('limit','limited','limitation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'limit','limited','limitation'), FIELD(b.spelling, 'limit','limited','limitation');

-- 76. live 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('live','lively','living')
WHERE a.spelling IN ('live','lively','living') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'live','lively','living'), FIELD(b.spelling, 'live','lively','living');

-- 77. locate 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('locate','locality','location')
WHERE a.spelling IN ('locate','locality','location') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'locate','locality','location'), FIELD(b.spelling, 'locate','locality','location');

-- 78. manage 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('manage','manager','management')
WHERE a.spelling IN ('manage','manager','management') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'manage','manager','management'), FIELD(b.spelling, 'manage','manager','management');

-- 79. marry 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('marry','married','marriage')
WHERE a.spelling IN ('marry','married','marriage') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'marry','married','marriage'), FIELD(b.spelling, 'marry','married','marriage');

-- 80. mean 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('mean','means','meaning')
WHERE a.spelling IN ('mean','means','meaning') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'mean','means','meaning'), FIELD(b.spelling, 'mean','means','meaning');

-- 81. minimum 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('minimum','minimize','miniature')
WHERE a.spelling IN ('minimum','minimize','miniature') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'minimum','minimize','miniature'), FIELD(b.spelling, 'minimum','minimize','miniature');

-- 82. motion 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('motion','motive','motivate')
WHERE a.spelling IN ('motion','motive','motivate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'motion','motive','motivate'), FIELD(b.spelling, 'motion','motive','motivate');

-- 83. music 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('music','musical','musician')
WHERE a.spelling IN ('music','musical','musician') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'music','musical','musician'), FIELD(b.spelling, 'music','musical','musician');

-- 84. nation 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('nation','national','nationality')
WHERE a.spelling IN ('nation','national','nationality') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'nation','national','nationality'), FIELD(b.spelling, 'nation','national','nationality');

-- 85. necessary 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('necessary','necessity','necessitate')
WHERE a.spelling IN ('necessary','necessity','necessitate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'necessary','necessity','necessitate'), FIELD(b.spelling, 'necessary','necessity','necessitate');

-- 86. notice 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('notice','notify','noticeable')
WHERE a.spelling IN ('notice','notify','noticeable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'notice','notify','noticeable'), FIELD(b.spelling, 'notice','notify','noticeable');

-- 87. object 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('object','objection','objective')
WHERE a.spelling IN ('object','objection','objective') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'object','objection','objective'), FIELD(b.spelling, 'object','objection','objective');

-- 88. obstacle 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('obstacle','obstruct','obstruction')
WHERE a.spelling IN ('obstacle','obstruct','obstruction') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'obstacle','obstruct','obstruction'), FIELD(b.spelling, 'obstacle','obstruct','obstruction');

-- 89. office 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('office','officer','official')
WHERE a.spelling IN ('office','officer','official') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'office','officer','official'), FIELD(b.spelling, 'office','officer','official');

-- 90. oppose 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('oppose','opponent','opposite')
WHERE a.spelling IN ('oppose','opponent','opposite') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'oppose','opponent','opposite'), FIELD(b.spelling, 'oppose','opponent','opposite');

-- 91. orient 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('orient','oriental','orientation')
WHERE a.spelling IN ('orient','oriental','orientation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'orient','oriental','orientation'), FIELD(b.spelling, 'orient','oriental','orientation');

-- 92. origin 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('origin','original','originate')
WHERE a.spelling IN ('origin','original','originate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'origin','original','originate'), FIELD(b.spelling, 'origin','original','originate');

-- 93. our 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('our','ours','ourselves')
WHERE a.spelling IN ('our','ours','ourselves') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'our','ours','ourselves'), FIELD(b.spelling, 'our','ours','ourselves');

-- 94. pack 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('pack','packet','package')
WHERE a.spelling IN ('pack','packet','package') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'pack','packet','package'), FIELD(b.spelling, 'pack','packet','package');

-- 95. part 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('part','partly','partial')
WHERE a.spelling IN ('part','partly','partial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'part','partly','partial'), FIELD(b.spelling, 'part','partly','partial');

-- 96. party 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('party','participant','participate')
WHERE a.spelling IN ('party','participant','participate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'party','participant','participate'), FIELD(b.spelling, 'party','participant','participate');

-- 97. please 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('please','pleasant','pleasure')
WHERE a.spelling IN ('please','pleasant','pleasure') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'please','pleasant','pleasure'), FIELD(b.spelling, 'please','pleasant','pleasure');

-- 98. politics 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('politics','political','politician')
WHERE a.spelling IN ('politics','political','politician') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'politics','political','politician'), FIELD(b.spelling, 'politics','political','politician');

-- 99. possible 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('possible','possibly','possibility')
WHERE a.spelling IN ('possible','possibly','possibility') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'possible','possibly','possibility'), FIELD(b.spelling, 'possible','possibly','possibility');

-- 100. present 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('present','presence','presently')
WHERE a.spelling IN ('present','presence','presently') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'present','presence','presently'), FIELD(b.spelling, 'present','presence','presently');

-- 101. propose 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('propose','proposal','proposition')
WHERE a.spelling IN ('propose','proposal','proposition') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'propose','proposal','proposition'), FIELD(b.spelling, 'propose','proposal','proposition');

-- 102. prosper 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('prosper','prosperity','prosperous')
WHERE a.spelling IN ('prosper','prosperity','prosperous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'prosper','prosperity','prosperous'), FIELD(b.spelling, 'prosper','prosperity','prosperous');

-- 103. quantify 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('quantify','quantity','quantitative')
WHERE a.spelling IN ('quantify','quantity','quantitative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'quantify','quantity','quantitative'), FIELD(b.spelling, 'quantify','quantity','quantitative');

-- 104. radiant 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('radiant','radiate','radioactive')
WHERE a.spelling IN ('radiant','radiate','radioactive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'radiant','radiate','radioactive'), FIELD(b.spelling, 'radiant','radiate','radioactive');

-- 105. read 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('read','reader','reading')
WHERE a.spelling IN ('read','reader','reading') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'read','reader','reading'), FIELD(b.spelling, 'read','reader','reading');

-- 106. real 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('real','reality','realistic')
WHERE a.spelling IN ('real','reality','realistic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'real','reality','realistic'), FIELD(b.spelling, 'real','reality','realistic');

-- 107. receipt 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('receipt','receive','reception')
WHERE a.spelling IN ('receipt','receive','reception') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'receipt','receive','reception'), FIELD(b.spelling, 'receipt','receive','reception');

-- 108. remain 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('remain','remains','remainder')
WHERE a.spelling IN ('remain','remains','remainder') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'remain','remains','remainder'), FIELD(b.spelling, 'remain','remains','remainder');

-- 109. repeat 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('repeat','repeatedly','repetition')
WHERE a.spelling IN ('repeat','repeatedly','repetition') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'repeat','repeatedly','repetition'), FIELD(b.spelling, 'repeat','repeatedly','repetition');

-- 110. request 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('request','require','requirement')
WHERE a.spelling IN ('request','require','requirement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'request','require','requirement'), FIELD(b.spelling, 'request','require','requirement');

-- 111. resist 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('resist','resistant','resistance')
WHERE a.spelling IN ('resist','resistant','resistance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'resist','resistant','resistance'), FIELD(b.spelling, 'resist','resistant','resistance');

-- 112. resolve 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('resolve','resolute','resolution')
WHERE a.spelling IN ('resolve','resolute','resolution') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'resolve','resolute','resolution'), FIELD(b.spelling, 'resolve','resolute','resolution');

-- 113. revolve 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('revolve','revolution','revolutionary')
WHERE a.spelling IN ('revolve','revolution','revolutionary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'revolve','revolution','revolutionary'), FIELD(b.spelling, 'revolve','revolution','revolutionary');

-- 114. safe 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('safe','safety','safeguard')
WHERE a.spelling IN ('safe','safety','safeguard') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'safe','safety','safeguard'), FIELD(b.spelling, 'safe','safety','safeguard');

-- 115. satisfy 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('satisfy','satisfaction','satisfactory')
WHERE a.spelling IN ('satisfy','satisfaction','satisfactory') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'satisfy','satisfaction','satisfactory'), FIELD(b.spelling, 'satisfy','satisfaction','satisfactory');

-- 116. science 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('science','scientist','scientific')
WHERE a.spelling IN ('science','scientist','scientific') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'science','scientist','scientific'), FIELD(b.spelling, 'science','scientist','scientific');

-- 117. signify 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('signify','significant','significance')
WHERE a.spelling IN ('signify','significant','significance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'signify','significant','significance'), FIELD(b.spelling, 'signify','significant','significance');

-- 118. skill 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('skill','skilled','skillful')
WHERE a.spelling IN ('skill','skilled','skillful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'skill','skilled','skillful'), FIELD(b.spelling, 'skill','skilled','skillful');

-- 119. special 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('special','speciality','specialize')
WHERE a.spelling IN ('special','speciality','specialize') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'special','speciality','specialize'), FIELD(b.spelling, 'special','speciality','specialize');

-- 120. suit 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('suit','suite','suitable')
WHERE a.spelling IN ('suit','suite','suitable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'suit','suite','suitable'), FIELD(b.spelling, 'suit','suite','suitable');

-- 121. suspect 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('suspect','suspicion','suspicious')
WHERE a.spelling IN ('suspect','suspicion','suspicious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'suspect','suspicion','suspicious'), FIELD(b.spelling, 'suspect','suspicion','suspicious');

-- 122. sympathy 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('sympathy','sympathize','sympathetic')
WHERE a.spelling IN ('sympathy','sympathize','sympathetic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'sympathy','sympathize','sympathetic'), FIELD(b.spelling, 'sympathy','sympathize','sympathetic');

-- 123. telegram 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('telegram','telegraph','telephone')
WHERE a.spelling IN ('telegram','telegraph','telephone') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'telegram','telegraph','telephone'), FIELD(b.spelling, 'telegram','telegraph','telephone');

-- 124. terror 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('terror','terrible','terrific')
WHERE a.spelling IN ('terror','terrible','terrific') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'terror','terrible','terrific'), FIELD(b.spelling, 'terror','terrible','terrific');

-- 125. tire 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tire','tired','tiresome')
WHERE a.spelling IN ('tire','tired','tiresome') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tire','tired','tiresome'), FIELD(b.spelling, 'tire','tired','tiresome');

-- 126. tolerant 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tolerant','tolerate','tolerance')
WHERE a.spelling IN ('tolerant','tolerate','tolerance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tolerant','tolerate','tolerance'), FIELD(b.spelling, 'tolerant','tolerate','tolerance');

-- 127. transform 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('transform','translate','translation')
WHERE a.spelling IN ('transform','translate','translation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'transform','translate','translation'), FIELD(b.spelling, 'transform','translate','translation');

-- 128. under 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('under','underlying','underneath')
WHERE a.spelling IN ('under','underlying','underneath') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'under','underlying','underneath'), FIELD(b.spelling, 'under','underlying','underneath');

-- 129. worth 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('worth','worthy','worthwhile')
WHERE a.spelling IN ('worth','worthy','worthwhile') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'worth','worthy','worthwhile'), FIELD(b.spelling, 'worth','worthy','worthwhile');

-- 130. your 家族（3 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('your','yours','yourself')
WHERE a.spelling IN ('your','yours','yourself') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'your','yours','yourself'), FIELD(b.spelling, 'your','yours','yourself');

-- 131. absent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('absent','absence')
WHERE a.spelling IN ('absent','absence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'absent','absence'), FIELD(b.spelling, 'absent','absence');

-- 132. abundant 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('abundant','abundance')
WHERE a.spelling IN ('abundant','abundance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'abundant','abundance'), FIELD(b.spelling, 'abundant','abundance');

-- 133. academy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('academy','academic')
WHERE a.spelling IN ('academy','academic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'academy','academic'), FIELD(b.spelling, 'academy','academic');

-- 134. accept 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('accept','acceptance')
WHERE a.spelling IN ('accept','acceptance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'accept','acceptance'), FIELD(b.spelling, 'accept','acceptance');

-- 135. accessory 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('accessory','accelerate')
WHERE a.spelling IN ('accessory','accelerate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'accessory','accelerate'), FIELD(b.spelling, 'accessory','accelerate');

-- 136. accident 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('accident','accidental')
WHERE a.spelling IN ('accident','accidental') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'accident','accidental'), FIELD(b.spelling, 'accident','accidental');

-- 137. accord 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('accord','accordance')
WHERE a.spelling IN ('accord','accordance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'accord','accordance'), FIELD(b.spelling, 'accord','accordance');

-- 138. accuracy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('accuracy','accurate')
WHERE a.spelling IN ('accuracy','accurate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'accuracy','accurate'), FIELD(b.spelling, 'accuracy','accurate');

-- 139. acquaint 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('acquaint','acquaintance')
WHERE a.spelling IN ('acquaint','acquaintance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'acquaint','acquaintance'), FIELD(b.spelling, 'acquaint','acquaintance');

-- 140. acquire 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('acquire','acquisition')
WHERE a.spelling IN ('acquire','acquisition') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'acquire','acquisition'), FIELD(b.spelling, 'acquire','acquisition');

-- 141. action 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('action','activate')
WHERE a.spelling IN ('action','activate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'action','activate'), FIELD(b.spelling, 'action','activate');

-- 142. active 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('active','activity')
WHERE a.spelling IN ('active','activity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'active','activity'), FIELD(b.spelling, 'active','activity');

-- 143. addition 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('addition','additional')
WHERE a.spelling IN ('addition','additional') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'addition','additional'), FIELD(b.spelling, 'addition','additional');

-- 144. admit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('admit','admission')
WHERE a.spelling IN ('admit','admission') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'admit','admission'), FIELD(b.spelling, 'admit','admission');

-- 145. advance 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('advance','advanced')
WHERE a.spelling IN ('advance','advanced') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'advance','advanced'), FIELD(b.spelling, 'advance','advanced');

-- 146. advice 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('advice','advise')
WHERE a.spelling IN ('advice','advise') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'advice','advise'), FIELD(b.spelling, 'advice','advise');

-- 147. affect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('affect','affection')
WHERE a.spelling IN ('affect','affection') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'affect','affection'), FIELD(b.spelling, 'affect','affection');

-- 148. after 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('after','afterward')
WHERE a.spelling IN ('after','afterward') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'after','afterward'), FIELD(b.spelling, 'after','afterward');

-- 149. agent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('agent','agency')
WHERE a.spelling IN ('agent','agency') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'agent','agency'), FIELD(b.spelling, 'agent','agency');

-- 150. allow 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('allow','allowance')
WHERE a.spelling IN ('allow','allowance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'allow','allowance'), FIELD(b.spelling, 'allow','allowance');

-- 151. along 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('along','alongside')
WHERE a.spelling IN ('along','alongside') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'along','alongside'), FIELD(b.spelling, 'along','alongside');

-- 152. ambition 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('ambition','ambitious')
WHERE a.spelling IN ('ambition','ambitious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'ambition','ambitious'), FIELD(b.spelling, 'ambition','ambitious');

-- 153. amplify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('amplify','amplifier')
WHERE a.spelling IN ('amplify','amplifier') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'amplify','amplifier'), FIELD(b.spelling, 'amplify','amplifier');

-- 154. analogy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('analogy','analogue')
WHERE a.spelling IN ('analogy','analogue') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'analogy','analogue'), FIELD(b.spelling, 'analogy','analogue');

-- 155. anxiety 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('anxiety','anxious')
WHERE a.spelling IN ('anxiety','anxious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'anxiety','anxious'), FIELD(b.spelling, 'anxiety','anxious');

-- 156. anyway 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('anyway','anywhere')
WHERE a.spelling IN ('anyway','anywhere') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'anyway','anywhere'), FIELD(b.spelling, 'anyway','anywhere');

-- 157. apology 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('apology','apologise')
WHERE a.spelling IN ('apology','apologise') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'apology','apologise'), FIELD(b.spelling, 'apology','apologise');

-- 158. appear 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('appear','appearance')
WHERE a.spelling IN ('appear','appearance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'appear','appearance'), FIELD(b.spelling, 'appear','appearance');

-- 159. applaud 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('applaud','applause')
WHERE a.spelling IN ('applaud','applause') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'applaud','applause'), FIELD(b.spelling, 'applaud','applause');

-- 160. appoint 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('appoint','appointment')
WHERE a.spelling IN ('appoint','appointment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'appoint','appointment'), FIELD(b.spelling, 'appoint','appointment');

-- 161. appraisal 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('appraisal','appreciate')
WHERE a.spelling IN ('appraisal','appreciate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'appraisal','appreciate'), FIELD(b.spelling, 'appraisal','appreciate');

-- 162. approach 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('approach','approximate')
WHERE a.spelling IN ('approach','approximate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'approach','approximate'), FIELD(b.spelling, 'approach','approximate');

-- 163. approve 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('approve','approval')
WHERE a.spelling IN ('approve','approval') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'approve','approval'), FIELD(b.spelling, 'approve','approval');

-- 164. architect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('architect','architecture')
WHERE a.spelling IN ('architect','architecture') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'architect','architecture'), FIELD(b.spelling, 'architect','architecture');

-- 165. argue 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('argue','argument')
WHERE a.spelling IN ('argue','argument') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'argue','argument'), FIELD(b.spelling, 'argue','argument');

-- 166. array 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('array','arrange')
WHERE a.spelling IN ('array','arrange') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'array','arrange'), FIELD(b.spelling, 'array','arrange');

-- 167. arrive 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('arrive','arrival')
WHERE a.spelling IN ('arrive','arrival') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'arrive','arrival'), FIELD(b.spelling, 'arrive','arrival');

-- 168. assemble 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('assemble','assembly')
WHERE a.spelling IN ('assemble','assembly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'assemble','assembly'), FIELD(b.spelling, 'assemble','assembly');

-- 169. asset 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('asset','assess')
WHERE a.spelling IN ('asset','assess') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'asset','assess'), FIELD(b.spelling, 'asset','assess');

-- 170. assign 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('assign','assignment')
WHERE a.spelling IN ('assign','assignment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'assign','assignment'), FIELD(b.spelling, 'assign','assignment');

-- 171. associate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('associate','association')
WHERE a.spelling IN ('associate','association') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'associate','association'), FIELD(b.spelling, 'associate','association');

-- 172. assume 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('assume','assumption')
WHERE a.spelling IN ('assume','assumption') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'assume','assumption'), FIELD(b.spelling, 'assume','assumption');

-- 173. assure 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('assure','assurance')
WHERE a.spelling IN ('assure','assurance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'assure','assurance'), FIELD(b.spelling, 'assure','assurance');

-- 174. attract 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('attract','attractive')
WHERE a.spelling IN ('attract','attractive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'attract','attractive'), FIELD(b.spelling, 'attract','attractive');

-- 175. audience 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('audience','auditorium')
WHERE a.spelling IN ('audience','auditorium') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'audience','auditorium'), FIELD(b.spelling, 'audience','auditorium');

-- 176. automatic 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('automatic','automation')
WHERE a.spelling IN ('automatic','automation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'automatic','automation'), FIELD(b.spelling, 'automatic','automation');

-- 177. avail 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('avail','available')
WHERE a.spelling IN ('avail','available') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'avail','available'), FIELD(b.spelling, 'avail','available');

-- 178. back 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('back','backward')
WHERE a.spelling IN ('back','backward') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'back','backward'), FIELD(b.spelling, 'back','backward');

-- 179. ball 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('ball','balloon')
WHERE a.spelling IN ('ball','balloon') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'ball','balloon'), FIELD(b.spelling, 'ball','balloon');

-- 180. bare 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('bare','barely')
WHERE a.spelling IN ('bare','barely') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'bare','barely'), FIELD(b.spelling, 'bare','barely');

-- 181. base 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('base','basement')
WHERE a.spelling IN ('base','basement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'base','basement'), FIELD(b.spelling, 'base','basement');

-- 182. basic 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('basic','basis')
WHERE a.spelling IN ('basic','basis') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'basic','basis'), FIELD(b.spelling, 'basic','basis');

-- 183. bear 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('bear','bearing')
WHERE a.spelling IN ('bear','bearing') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'bear','bearing'), FIELD(b.spelling, 'bear','bearing');

-- 184. beauty 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('beauty','beautiful')
WHERE a.spelling IN ('beauty','beautiful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'beauty','beautiful'), FIELD(b.spelling, 'beauty','beautiful');

-- 185. begin 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('begin','beginning')
WHERE a.spelling IN ('begin','beginning') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'begin','beginning'), FIELD(b.spelling, 'begin','beginning');

-- 186. behave 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('behave','behavior')
WHERE a.spelling IN ('behave','behavior') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'behave','behavior'), FIELD(b.spelling, 'behave','behavior');

-- 187. belief 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('belief','believe')
WHERE a.spelling IN ('belief','believe') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'belief','believe'), FIELD(b.spelling, 'belief','believe');

-- 188. benefit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('benefit','beneficial')
WHERE a.spelling IN ('benefit','beneficial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'benefit','beneficial'), FIELD(b.spelling, 'benefit','beneficial');

-- 189. break 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('break','breach')
WHERE a.spelling IN ('break','breach') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'break','breach'), FIELD(b.spelling, 'break','breach');

-- 190. breath 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('breath','breathe')
WHERE a.spelling IN ('breath','breathe') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'breath','breathe'), FIELD(b.spelling, 'breath','breathe');

-- 191. build 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('build','building')
WHERE a.spelling IN ('build','building') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'build','building'), FIELD(b.spelling, 'build','building');

-- 192. capable 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('capable','capacity')
WHERE a.spelling IN ('capable','capacity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'capable','capacity'), FIELD(b.spelling, 'capable','capacity');

-- 193. capital 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('capital','capitalism')
WHERE a.spelling IN ('capital','capitalism') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'capital','capitalism'), FIELD(b.spelling, 'capital','capitalism');

-- 194. captive 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('captive','capture')
WHERE a.spelling IN ('captive','capture') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'captive','capture'), FIELD(b.spelling, 'captive','capture');

-- 195. care 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('care','careful')
WHERE a.spelling IN ('care','careful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'care','careful'), FIELD(b.spelling, 'care','careful');

-- 196. carry 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('carry','carrier')
WHERE a.spelling IN ('carry','carrier') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'carry','carrier'), FIELD(b.spelling, 'carry','carrier');

-- 197. caution 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('caution','cautious')
WHERE a.spelling IN ('caution','cautious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'caution','cautious'), FIELD(b.spelling, 'caution','cautious');

-- 198. cent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('cent','centigrade')
WHERE a.spelling IN ('cent','centigrade') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'cent','centigrade'), FIELD(b.spelling, 'cent','centigrade');

-- 199. centre 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('centre','central')
WHERE a.spelling IN ('centre','central') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'centre','central'), FIELD(b.spelling, 'centre','central');

-- 200. certain 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('certain','certainly')
WHERE a.spelling IN ('certain','certainly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'certain','certainly'), FIELD(b.spelling, 'certain','certainly');

-- 201. certify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('certify','certificate')
WHERE a.spelling IN ('certify','certificate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'certify','certificate'), FIELD(b.spelling, 'certify','certificate');

-- 202. chair 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('chair','chairman')
WHERE a.spelling IN ('chair','chairman') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'chair','chairman'), FIELD(b.spelling, 'chair','chairman');

-- 203. Christ 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('Christ','Christian')
WHERE a.spelling IN ('Christ','Christian') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'Christ','Christian'), FIELD(b.spelling, 'Christ','Christian');

-- 204. circular 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('circular','circulate')
WHERE a.spelling IN ('circular','circulate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'circular','circulate'), FIELD(b.spelling, 'circular','circulate');

-- 205. civil 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('civil','civilian')
WHERE a.spelling IN ('civil','civilian') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'civil','civilian'), FIELD(b.spelling, 'civil','civilian');

-- 206. civilize 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('civilize','civilization')
WHERE a.spelling IN ('civilize','civilization') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'civilize','civilization'), FIELD(b.spelling, 'civilize','civilization');

-- 207. classify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('classify','classification')
WHERE a.spelling IN ('classify','classification') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'classify','classification'), FIELD(b.spelling, 'classify','classification');

-- 208. clothe 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('clothe','clothes')
WHERE a.spelling IN ('clothe','clothes') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'clothe','clothes'), FIELD(b.spelling, 'clothe','clothes');

-- 209. coincide 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('coincide','coincidence')
WHERE a.spelling IN ('coincide','coincidence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'coincide','coincidence'), FIELD(b.spelling, 'coincide','coincidence');

-- 210. collide 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('collide','collision')
WHERE a.spelling IN ('collide','collision') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'collide','collision'), FIELD(b.spelling, 'collide','collision');

-- 211. colony 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('colony','colonial')
WHERE a.spelling IN ('colony','colonial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'colony','colonial'), FIELD(b.spelling, 'colony','colonial');

-- 212. combine 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('combine','combination')
WHERE a.spelling IN ('combine','combination') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'combine','combination'), FIELD(b.spelling, 'combine','combination');

-- 213. comfort 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('comfort','comfortable')
WHERE a.spelling IN ('comfort','comfortable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'comfort','comfortable'), FIELD(b.spelling, 'comfort','comfortable');

-- 214. commerce 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('commerce','commercial')
WHERE a.spelling IN ('commerce','commercial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'commerce','commercial'), FIELD(b.spelling, 'commerce','commercial');

-- 215. committee 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('committee','commission')
WHERE a.spelling IN ('committee','commission') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'committee','commission'), FIELD(b.spelling, 'committee','commission');

-- 216. communicate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('communicate','communication')
WHERE a.spelling IN ('communicate','communication') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'communicate','communication'), FIELD(b.spelling, 'communicate','communication');

-- 217. compensate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('compensate','compensation')
WHERE a.spelling IN ('compensate','compensation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'compensate','compensation'), FIELD(b.spelling, 'compensate','compensation');

-- 218. compute 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('compute','computer')
WHERE a.spelling IN ('compute','computer') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'compute','computer'), FIELD(b.spelling, 'compute','computer');

-- 219. concentrate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('concentrate','concentration')
WHERE a.spelling IN ('concentrate','concentration') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'concentrate','concentration'), FIELD(b.spelling, 'concentrate','concentration');

-- 220. concept 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('concept','conceive')
WHERE a.spelling IN ('concept','conceive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'concept','conceive'), FIELD(b.spelling, 'concept','conceive');

-- 221. conduct 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('conduct','conductor')
WHERE a.spelling IN ('conduct','conductor') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'conduct','conductor'), FIELD(b.spelling, 'conduct','conductor');

-- 222. confuse 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('confuse','confusion')
WHERE a.spelling IN ('confuse','confusion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'confuse','confusion'), FIELD(b.spelling, 'confuse','confusion');

-- 223. congratulate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('congratulate','congratulation')
WHERE a.spelling IN ('congratulate','congratulation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'congratulate','congratulation'), FIELD(b.spelling, 'congratulate','congratulation');

-- 224. connect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('connect','connection')
WHERE a.spelling IN ('connect','connection') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'connect','connection'), FIELD(b.spelling, 'connect','connection');

-- 225. conquer 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('conquer','conquest')
WHERE a.spelling IN ('conquer','conquest') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'conquer','conquest'), FIELD(b.spelling, 'conquer','conquest');

-- 226. conscience 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('conscience','conscientious')
WHERE a.spelling IN ('conscience','conscientious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'conscience','conscientious'), FIELD(b.spelling, 'conscience','conscientious');

-- 227. consent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('consent','consensus')
WHERE a.spelling IN ('consent','consensus') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'consent','consensus'), FIELD(b.spelling, 'consent','consensus');

-- 228. consequence 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('consequence','consequently')
WHERE a.spelling IN ('consequence','consequently') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'consequence','consequently'), FIELD(b.spelling, 'consequence','consequently');

-- 229. conservation 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('conservation','conservative')
WHERE a.spelling IN ('conservation','conservative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'conservation','conservative'), FIELD(b.spelling, 'conservation','conservative');

-- 230. consume 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('consume','consumption')
WHERE a.spelling IN ('consume','consumption') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'consume','consumption'), FIELD(b.spelling, 'consume','consumption');

-- 231. contend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('contend','contest')
WHERE a.spelling IN ('contend','contest') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'contend','contest'), FIELD(b.spelling, 'contend','contest');

-- 232. contribute 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('contribute','contribution')
WHERE a.spelling IN ('contribute','contribution') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'contribute','contribution'), FIELD(b.spelling, 'contribute','contribution');

-- 233. controversy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('controversy','controversial')
WHERE a.spelling IN ('controversy','controversial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'controversy','controversial'), FIELD(b.spelling, 'controversy','controversial');

-- 234. convenient 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('convenient','convenience')
WHERE a.spelling IN ('convenient','convenience') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'convenient','convenience'), FIELD(b.spelling, 'convenient','convenience');

-- 235. convention 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('convention','conventional')
WHERE a.spelling IN ('convention','conventional') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'convention','conventional'), FIELD(b.spelling, 'convention','conventional');

-- 236. convert 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('convert','conversion')
WHERE a.spelling IN ('convert','conversion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'convert','conversion'), FIELD(b.spelling, 'convert','conversion');

-- 237. convince 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('convince','conviction')
WHERE a.spelling IN ('convince','conviction') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'convince','conviction'), FIELD(b.spelling, 'convince','conviction');

-- 238. cooperate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('cooperate','cooperative')
WHERE a.spelling IN ('cooperate','cooperative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'cooperate','cooperative'), FIELD(b.spelling, 'cooperate','cooperative');

-- 239. cost 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('cost','costly')
WHERE a.spelling IN ('cost','costly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'cost','costly'), FIELD(b.spelling, 'cost','costly');

-- 240. count 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('count','counter')
WHERE a.spelling IN ('count','counter') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'count','counter'), FIELD(b.spelling, 'count','counter');

-- 241. country 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('country','countryside')
WHERE a.spelling IN ('country','countryside') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'country','countryside'), FIELD(b.spelling, 'country','countryside');

-- 242. court 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('court','courtyard')
WHERE a.spelling IN ('court','courtyard') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'court','courtyard'), FIELD(b.spelling, 'court','courtyard');

-- 243. create 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('create','creative')
WHERE a.spelling IN ('create','creative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'create','creative'), FIELD(b.spelling, 'create','creative');

-- 244. crime 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('crime','criminal')
WHERE a.spelling IN ('crime','criminal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'crime','criminal'), FIELD(b.spelling, 'crime','criminal');

-- 245. culture 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('culture','cultivate')
WHERE a.spelling IN ('culture','cultivate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'culture','cultivate'), FIELD(b.spelling, 'culture','cultivate');

-- 246. curious 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('curious','curiosity')
WHERE a.spelling IN ('curious','curiosity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'curious','curiosity'), FIELD(b.spelling, 'curious','curiosity');

-- 247. current 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('current','currency')
WHERE a.spelling IN ('current','currency') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'current','currency'), FIELD(b.spelling, 'current','currency');

-- 248. custom 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('custom','customary')
WHERE a.spelling IN ('custom','customary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'custom','customary'), FIELD(b.spelling, 'custom','customary');

-- 249. danger 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('danger','dangerous')
WHERE a.spelling IN ('danger','dangerous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'danger','dangerous'), FIELD(b.spelling, 'danger','dangerous');

-- 250. data 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('data','database')
WHERE a.spelling IN ('data','database') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'data','database'), FIELD(b.spelling, 'data','database');

-- 251. dead 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('dead','deadly')
WHERE a.spelling IN ('dead','deadly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'dead','deadly'), FIELD(b.spelling, 'dead','deadly');

-- 252. deceit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('deceit','deceive')
WHERE a.spelling IN ('deceit','deceive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'deceit','deceive'), FIELD(b.spelling, 'deceit','deceive');

-- 253. declare 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('declare','declaration')
WHERE a.spelling IN ('declare','declaration') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'declare','declaration'), FIELD(b.spelling, 'declare','declaration');

-- 254. deduce 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('deduce','deduct')
WHERE a.spelling IN ('deduce','deduct') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'deduce','deduct'), FIELD(b.spelling, 'deduce','deduct');

-- 255. defend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('defend','defence')
WHERE a.spelling IN ('defend','defence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'defend','defence'), FIELD(b.spelling, 'defend','defence');

-- 256. deficit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('deficit','deficiency')
WHERE a.spelling IN ('deficit','deficiency') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'deficit','deficiency'), FIELD(b.spelling, 'deficit','deficiency');

-- 257. define 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('define','definition')
WHERE a.spelling IN ('define','definition') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'define','definition'), FIELD(b.spelling, 'define','definition');

-- 258. delicate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('delicate','delicious')
WHERE a.spelling IN ('delicate','delicious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'delicate','delicious'), FIELD(b.spelling, 'delicate','delicious');

-- 259. deliver 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('deliver','delivery')
WHERE a.spelling IN ('deliver','delivery') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'deliver','delivery'), FIELD(b.spelling, 'deliver','delivery');

-- 260. democracy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('democracy','democratic')
WHERE a.spelling IN ('democracy','democratic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'democracy','democratic'), FIELD(b.spelling, 'democracy','democratic');

-- 261. dense 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('dense','density')
WHERE a.spelling IN ('dense','density') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'dense','density'), FIELD(b.spelling, 'dense','density');

-- 262. depart 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('depart','departure')
WHERE a.spelling IN ('depart','departure') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'depart','departure'), FIELD(b.spelling, 'depart','departure');

-- 263. depend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('depend','dependent')
WHERE a.spelling IN ('depend','dependent') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'depend','dependent'), FIELD(b.spelling, 'depend','dependent');

-- 264. descend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('descend','descent')
WHERE a.spelling IN ('descend','descent') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'descend','descent'), FIELD(b.spelling, 'descend','descent');

-- 265. describe 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('describe','description')
WHERE a.spelling IN ('describe','description') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'describe','description'), FIELD(b.spelling, 'describe','description');

-- 266. destroy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('destroy','destructive')
WHERE a.spelling IN ('destroy','destructive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'destroy','destructive'), FIELD(b.spelling, 'destroy','destructive');

-- 267. detect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('detect','detector')
WHERE a.spelling IN ('detect','detector') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'detect','detector'), FIELD(b.spelling, 'detect','detector');

-- 268. device 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('device','devise')
WHERE a.spelling IN ('device','devise') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'device','devise'), FIELD(b.spelling, 'device','devise');

-- 269. dictate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('dictate','dictation')
WHERE a.spelling IN ('dictate','dictation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'dictate','dictation'), FIELD(b.spelling, 'dictate','dictation');

-- 270. difficult 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('difficult','difficulty')
WHERE a.spelling IN ('difficult','difficulty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'difficult','difficulty'), FIELD(b.spelling, 'difficult','difficulty');

-- 271. disaster 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('disaster','disastrous')
WHERE a.spelling IN ('disaster','disastrous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'disaster','disastrous'), FIELD(b.spelling, 'disaster','disastrous');

-- 272. discover 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('discover','discovery')
WHERE a.spelling IN ('discover','discovery') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'discover','discovery'), FIELD(b.spelling, 'discover','discovery');

-- 273. dispose 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('dispose','disposal')
WHERE a.spelling IN ('dispose','disposal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'dispose','disposal'), FIELD(b.spelling, 'dispose','disposal');

-- 274. distinction 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('distinction','distinguish')
WHERE a.spelling IN ('distinction','distinguish') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'distinction','distinguish'), FIELD(b.spelling, 'distinction','distinguish');

-- 275. divert 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('divert','diversion')
WHERE a.spelling IN ('divert','diversion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'divert','diversion'), FIELD(b.spelling, 'divert','diversion');

-- 276. doctor 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('doctor','doctorate')
WHERE a.spelling IN ('doctor','doctorate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'doctor','doctorate'), FIELD(b.spelling, 'doctor','doctorate');

-- 277. document 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('document','documentary')
WHERE a.spelling IN ('document','documentary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'document','documentary'), FIELD(b.spelling, 'document','documentary');

-- 278. dominant 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('dominant','dominate')
WHERE a.spelling IN ('dominant','dominate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'dominant','dominate'), FIELD(b.spelling, 'dominant','dominate');

-- 279. door 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('door','doorway')
WHERE a.spelling IN ('door','doorway') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'door','doorway'), FIELD(b.spelling, 'door','doorway');

-- 280. down 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('down','downward')
WHERE a.spelling IN ('down','downward') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'down','downward'), FIELD(b.spelling, 'down','downward');

-- 281. drama 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('drama','dramatic')
WHERE a.spelling IN ('drama','dramatic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'drama','dramatic'), FIELD(b.spelling, 'drama','dramatic');

-- 282. drive 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('drive','driver')
WHERE a.spelling IN ('drive','driver') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'drive','driver'), FIELD(b.spelling, 'drive','driver');

-- 283. durable 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('durable','duration')
WHERE a.spelling IN ('durable','duration') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'durable','duration'), FIELD(b.spelling, 'durable','duration');

-- 284. east 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('east','eastern')
WHERE a.spelling IN ('east','eastern') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'east','eastern'), FIELD(b.spelling, 'east','eastern');

-- 285. educate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('educate','education')
WHERE a.spelling IN ('educate','education') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'educate','education'), FIELD(b.spelling, 'educate','education');

-- 286. effect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('effect','effective')
WHERE a.spelling IN ('effect','effective') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'effect','effective'), FIELD(b.spelling, 'effect','effective');

-- 287. efficient 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('efficient','efficiency')
WHERE a.spelling IN ('efficient','efficiency') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'efficient','efficiency'), FIELD(b.spelling, 'efficient','efficiency');

-- 288. elder 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('elder','elderly')
WHERE a.spelling IN ('elder','elderly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'elder','elderly'), FIELD(b.spelling, 'elder','elderly');

-- 289. electron 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('electron','electronic')
WHERE a.spelling IN ('electron','electronic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'electron','electronic'), FIELD(b.spelling, 'electron','electronic');

-- 290. element 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('element','elementary')
WHERE a.spelling IN ('element','elementary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'element','elementary'), FIELD(b.spelling, 'element','elementary');

-- 291. emphasis 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('emphasis','emphasize')
WHERE a.spelling IN ('emphasis','emphasize') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'emphasis','emphasize'), FIELD(b.spelling, 'emphasis','emphasize');

-- 292. enclose 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('enclose','enclosure')
WHERE a.spelling IN ('enclose','enclosure') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'enclose','enclosure'), FIELD(b.spelling, 'enclose','enclosure');

-- 293. endure 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('endure','endurance')
WHERE a.spelling IN ('endure','endurance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'endure','endurance'), FIELD(b.spelling, 'endure','endurance');

-- 294. energy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('energy','energetic')
WHERE a.spelling IN ('energy','energetic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'energy','energetic'), FIELD(b.spelling, 'energy','energetic');

-- 295. engage 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('engage','engagement')
WHERE a.spelling IN ('engage','engagement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'engage','engagement'), FIELD(b.spelling, 'engage','engagement');

-- 296. engineer 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('engineer','engineering')
WHERE a.spelling IN ('engineer','engineering') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'engineer','engineering'), FIELD(b.spelling, 'engineer','engineering');

-- 297. entertain 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('entertain','entertainment')
WHERE a.spelling IN ('entertain','entertainment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'entertain','entertainment'), FIELD(b.spelling, 'entertain','entertainment');

-- 298. enthusiasm 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('enthusiasm','enthusiastic')
WHERE a.spelling IN ('enthusiasm','enthusiastic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'enthusiasm','enthusiastic'), FIELD(b.spelling, 'enthusiasm','enthusiastic');

-- 299. entry 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('entry','entrance')
WHERE a.spelling IN ('entry','entrance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'entry','entrance'), FIELD(b.spelling, 'entry','entrance');

-- 300. error 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('error','erroneous')
WHERE a.spelling IN ('error','erroneous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'error','erroneous'), FIELD(b.spelling, 'error','erroneous');

-- 301. essence 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('essence','essential')
WHERE a.spelling IN ('essence','essential') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'essence','essential'), FIELD(b.spelling, 'essence','essential');

-- 302. establish 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('establish','establishment')
WHERE a.spelling IN ('establish','establishment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'establish','establishment'), FIELD(b.spelling, 'establish','establishment');

-- 303. everyone 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('everyone','everybody')
WHERE a.spelling IN ('everyone','everybody') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'everyone','everybody'), FIELD(b.spelling, 'everyone','everybody');

-- 304. evident 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('evident','evidence')
WHERE a.spelling IN ('evident','evidence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'evident','evidence'), FIELD(b.spelling, 'evident','evidence');

-- 305. evolve 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('evolve','evolution')
WHERE a.spelling IN ('evolve','evolution') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'evolve','evolution'), FIELD(b.spelling, 'evolve','evolution');

-- 306. exam 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('exam','examine')
WHERE a.spelling IN ('exam','examine') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'exam','examine'), FIELD(b.spelling, 'exam','examine');

-- 307. excel 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('excel','exceed')
WHERE a.spelling IN ('excel','exceed') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'excel','exceed'), FIELD(b.spelling, 'excel','exceed');

-- 308. execute 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('execute','executive')
WHERE a.spelling IN ('execute','executive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'execute','executive'), FIELD(b.spelling, 'execute','executive');

-- 309. exhibit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('exhibit','exhibition')
WHERE a.spelling IN ('exhibit','exhibition') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'exhibit','exhibition'), FIELD(b.spelling, 'exhibit','exhibition');

-- 310. exist 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('exist','existence')
WHERE a.spelling IN ('exist','existence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'exist','existence'), FIELD(b.spelling, 'exist','existence');

-- 311. expand 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('expand','expansion')
WHERE a.spelling IN ('expand','expansion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'expand','expansion'), FIELD(b.spelling, 'expand','expansion');

-- 312. expect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('expect','expectation')
WHERE a.spelling IN ('expect','expectation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'expect','expectation'), FIELD(b.spelling, 'expect','expectation');

-- 313. experiment 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('experiment','experimental')
WHERE a.spelling IN ('experiment','experimental') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'experiment','experimental'), FIELD(b.spelling, 'experiment','experimental');

-- 314. explain 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('explain','explanation')
WHERE a.spelling IN ('explain','explanation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'explain','explanation'), FIELD(b.spelling, 'explain','explanation');

-- 315. expose 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('expose','exposure')
WHERE a.spelling IN ('expose','exposure') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'expose','exposure'), FIELD(b.spelling, 'expose','exposure');

-- 316. express 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('express','expression')
WHERE a.spelling IN ('express','expression') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'express','expression'), FIELD(b.spelling, 'express','expression');

-- 317. extend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('extend','extension')
WHERE a.spelling IN ('extend','extension') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'extend','extension'), FIELD(b.spelling, 'extend','extension');

-- 318. exterior 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('exterior','external')
WHERE a.spelling IN ('exterior','external') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'exterior','external'), FIELD(b.spelling, 'exterior','external');

-- 319. extinct 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('extinct','extinguish')
WHERE a.spelling IN ('extinct','extinguish') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'extinct','extinguish'), FIELD(b.spelling, 'extinct','extinguish');

-- 320. extra 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('extra','extraordinary')
WHERE a.spelling IN ('extra','extraordinary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'extra','extraordinary'), FIELD(b.spelling, 'extra','extraordinary');

-- 321. facility 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('facility','facilitate')
WHERE a.spelling IN ('facility','facilitate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'facility','facilitate'), FIELD(b.spelling, 'facility','facilitate');

-- 322. fail 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fail','failure')
WHERE a.spelling IN ('fail','failure') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fail','failure'), FIELD(b.spelling, 'fail','failure');

-- 323. fair 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fair','fairly')
WHERE a.spelling IN ('fair','fairly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fair','fairly'), FIELD(b.spelling, 'fair','fairly');

-- 324. fantasy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fantasy','fantastic')
WHERE a.spelling IN ('fantasy','fantastic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fantasy','fantastic'), FIELD(b.spelling, 'fantasy','fantastic');

-- 325. farm 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('farm','farmer')
WHERE a.spelling IN ('farm','farmer') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'farm','farmer'), FIELD(b.spelling, 'farm','farmer');

-- 326. fashion 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fashion','fashionable')
WHERE a.spelling IN ('fashion','fashionable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fashion','fashionable'), FIELD(b.spelling, 'fashion','fashionable');

-- 327. fault 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fault','faulty')
WHERE a.spelling IN ('fault','faulty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fault','faulty'), FIELD(b.spelling, 'fault','faulty');

-- 328. fear 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fear','fearful')
WHERE a.spelling IN ('fear','fearful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fear','fearful'), FIELD(b.spelling, 'fear','fearful');

-- 329. federal 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('federal','federation')
WHERE a.spelling IN ('federal','federation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'federal','federation'), FIELD(b.spelling, 'federal','federation');

-- 330. fellow 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fellow','fellowship')
WHERE a.spelling IN ('fellow','fellowship') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fellow','fellowship'), FIELD(b.spelling, 'fellow','fellowship');

-- 331. final 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('final','finally')
WHERE a.spelling IN ('final','finally') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'final','finally'), FIELD(b.spelling, 'final','finally');

-- 332. finance 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('finance','financial')
WHERE a.spelling IN ('finance','financial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'finance','financial'), FIELD(b.spelling, 'finance','financial');

-- 333. find 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('find','finding')
WHERE a.spelling IN ('find','finding') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'find','finding'), FIELD(b.spelling, 'find','finding');

-- 334. fish 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fish','fisherman')
WHERE a.spelling IN ('fish','fisherman') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fish','fisherman'), FIELD(b.spelling, 'fish','fisherman');

-- 335. follow 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('follow','following')
WHERE a.spelling IN ('follow','following') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'follow','following'), FIELD(b.spelling, 'follow','following');

-- 336. foreign 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('foreign','foreigner')
WHERE a.spelling IN ('foreign','foreigner') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'foreign','foreigner'), FIELD(b.spelling, 'foreign','foreigner');

-- 337. found 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('found','foundation')
WHERE a.spelling IN ('found','foundation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'found','foundation'), FIELD(b.spelling, 'found','foundation');

-- 338. frame 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('frame','framework')
WHERE a.spelling IN ('frame','framework') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'frame','framework'), FIELD(b.spelling, 'frame','framework');

-- 339. free 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('free','freedom')
WHERE a.spelling IN ('free','freedom') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'free','freedom'), FIELD(b.spelling, 'free','freedom');

-- 340. friendly 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('friendly','friendship')
WHERE a.spelling IN ('friendly','friendship') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'friendly','friendship'), FIELD(b.spelling, 'friendly','friendship');

-- 341. fruit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('fruit','fruitful')
WHERE a.spelling IN ('fruit','fruitful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'fruit','fruitful'), FIELD(b.spelling, 'fruit','fruitful');

-- 342. gentle 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('gentle','gently')
WHERE a.spelling IN ('gentle','gently') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'gentle','gently'), FIELD(b.spelling, 'gentle','gently');

-- 343. globe 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('globe','global')
WHERE a.spelling IN ('globe','global') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'globe','global'), FIELD(b.spelling, 'globe','global');

-- 344. glory 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('glory','glorious')
WHERE a.spelling IN ('glory','glorious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'glory','glorious'), FIELD(b.spelling, 'glory','glorious');

-- 345. gold 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('gold','golden')
WHERE a.spelling IN ('gold','golden') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'gold','golden'), FIELD(b.spelling, 'gold','golden');

-- 346. good 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('good','goodness')
WHERE a.spelling IN ('good','goodness') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'good','goodness'), FIELD(b.spelling, 'good','goodness');

-- 347. grace 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('grace','graceful')
WHERE a.spelling IN ('grace','graceful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'grace','graceful'), FIELD(b.spelling, 'grace','graceful');

-- 348. grateful 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('grateful','gratitude')
WHERE a.spelling IN ('grateful','gratitude') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'grateful','gratitude'), FIELD(b.spelling, 'grateful','gratitude');

-- 349. grave 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('grave','gravity')
WHERE a.spelling IN ('grave','gravity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'grave','gravity'), FIELD(b.spelling, 'grave','gravity');

-- 350. greet 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('greet','greeting')
WHERE a.spelling IN ('greet','greeting') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'greet','greeting'), FIELD(b.spelling, 'greet','greeting');

-- 351. grief 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('grief','grieve')
WHERE a.spelling IN ('grief','grieve') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'grief','grieve'), FIELD(b.spelling, 'grief','grieve');

-- 352. guilt 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('guilt','guilty')
WHERE a.spelling IN ('guilt','guilty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'guilt','guilty'), FIELD(b.spelling, 'guilt','guilty');

-- 353. haste 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('haste','hasty')
WHERE a.spelling IN ('haste','hasty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'haste','hasty'), FIELD(b.spelling, 'haste','hasty');

-- 354. heading 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('heading','headline')
WHERE a.spelling IN ('heading','headline') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'heading','headline'), FIELD(b.spelling, 'heading','headline');

-- 355. health 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('health','healthy')
WHERE a.spelling IN ('health','healthy') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'health','healthy'), FIELD(b.spelling, 'health','healthy');

-- 356. hear 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('hear','hearing')
WHERE a.spelling IN ('hear','hearing') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'hear','hearing'), FIELD(b.spelling, 'hear','hearing');

-- 357. help 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('help','helpful')
WHERE a.spelling IN ('help','helpful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'help','helpful'), FIELD(b.spelling, 'help','helpful');

-- 358. hence 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('hence','henceforth')
WHERE a.spelling IN ('hence','henceforth') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'hence','henceforth'), FIELD(b.spelling, 'hence','henceforth');

-- 359. hers 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('hers','herself')
WHERE a.spelling IN ('hers','herself') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'hers','herself'), FIELD(b.spelling, 'hers','herself');

-- 360. home 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('home','homework')
WHERE a.spelling IN ('home','homework') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'home','homework'), FIELD(b.spelling, 'home','homework');

-- 361. honor 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('honor','honorable')
WHERE a.spelling IN ('honor','honorable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'honor','honorable'), FIELD(b.spelling, 'honor','honorable');

-- 362. hope 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('hope','hopeful')
WHERE a.spelling IN ('hope','hopeful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'hope','hopeful'), FIELD(b.spelling, 'hope','hopeful');

-- 363. horizon 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('horizon','horizontal')
WHERE a.spelling IN ('horizon','horizontal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'horizon','horizontal'), FIELD(b.spelling, 'horizon','horizontal');

-- 364. host 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('host','hostess')
WHERE a.spelling IN ('host','hostess') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'host','hostess'), FIELD(b.spelling, 'host','hostess');

-- 365. household 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('household','housewife')
WHERE a.spelling IN ('household','housewife') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'household','housewife'), FIELD(b.spelling, 'household','housewife');

-- 366. human 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('human','humanity')
WHERE a.spelling IN ('human','humanity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'human','humanity'), FIELD(b.spelling, 'human','humanity');

-- 367. humid 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('humid','humidity')
WHERE a.spelling IN ('humid','humidity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'humid','humidity'), FIELD(b.spelling, 'humid','humidity');

-- 368. humor 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('humor','humorous')
WHERE a.spelling IN ('humor','humorous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'humor','humorous'), FIELD(b.spelling, 'humor','humorous');

-- 369. hunger 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('hunger','hungry')
WHERE a.spelling IN ('hunger','hungry') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'hunger','hungry'), FIELD(b.spelling, 'hunger','hungry');

-- 370. identify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('identify','identification')
WHERE a.spelling IN ('identify','identification') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'identify','identification'), FIELD(b.spelling, 'identify','identification');

-- 371. identity 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('identity','identical')
WHERE a.spelling IN ('identity','identical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'identity','identical'), FIELD(b.spelling, 'identity','identical');

-- 372. ignorant 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('ignorant','ignorance')
WHERE a.spelling IN ('ignorant','ignorance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'ignorant','ignorance'), FIELD(b.spelling, 'ignorant','ignorance');

-- 373. imitate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('imitate','imitation')
WHERE a.spelling IN ('imitate','imitation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'imitate','imitation'), FIELD(b.spelling, 'imitate','imitation');

-- 374. imperial 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('imperial','imperative')
WHERE a.spelling IN ('imperial','imperative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'imperial','imperative'), FIELD(b.spelling, 'imperial','imperative');

-- 375. imply 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('imply','implication')
WHERE a.spelling IN ('imply','implication') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'imply','implication'), FIELD(b.spelling, 'imply','implication');

-- 376. important 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('important','importance')
WHERE a.spelling IN ('important','importance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'important','importance'), FIELD(b.spelling, 'important','importance');

-- 377. improve 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('improve','improvement')
WHERE a.spelling IN ('improve','improvement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'improve','improvement'), FIELD(b.spelling, 'improve','improvement');

-- 378. include 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('include','inclusive')
WHERE a.spelling IN ('include','inclusive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'include','inclusive'), FIELD(b.spelling, 'include','inclusive');

-- 379. increase 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('increase','increasingly')
WHERE a.spelling IN ('increase','increasingly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'increase','increasingly'), FIELD(b.spelling, 'increase','increasingly');

-- 380. independent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('independent','independence')
WHERE a.spelling IN ('independent','independence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'independent','independence'), FIELD(b.spelling, 'independent','independence');

-- 381. indignant 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('indignant','indignation')
WHERE a.spelling IN ('indignant','indignation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'indignant','indignation'), FIELD(b.spelling, 'indignant','indignation');

-- 382. infect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('infect','infectious')
WHERE a.spelling IN ('infect','infectious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'infect','infectious'), FIELD(b.spelling, 'infect','infectious');

-- 383. infer 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('infer','inference')
WHERE a.spelling IN ('infer','inference') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'infer','inference'), FIELD(b.spelling, 'infer','inference');

-- 384. influence 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('influence','influential')
WHERE a.spelling IN ('influence','influential') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'influence','influential'), FIELD(b.spelling, 'influence','influential');

-- 385. inform 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('inform','information')
WHERE a.spelling IN ('inform','information') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'inform','information'), FIELD(b.spelling, 'inform','information');

-- 386. initiate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('initiate','initiative')
WHERE a.spelling IN ('initiate','initiative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'initiate','initiative'), FIELD(b.spelling, 'initiate','initiative');

-- 387. injure 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('injure','injury')
WHERE a.spelling IN ('injure','injury') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'injure','injury'), FIELD(b.spelling, 'injure','injury');

-- 388. inspire 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('inspire','inspiration')
WHERE a.spelling IN ('inspire','inspiration') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'inspire','inspiration'), FIELD(b.spelling, 'inspire','inspiration');

-- 389. instant 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('instant','instantaneous')
WHERE a.spelling IN ('instant','instantaneous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'instant','instantaneous'), FIELD(b.spelling, 'instant','instantaneous');

-- 390. institute 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('institute','institution')
WHERE a.spelling IN ('institute','institution') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'institute','institution'), FIELD(b.spelling, 'institute','institution');

-- 391. instruct 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('instruct','instruction')
WHERE a.spelling IN ('instruct','instruction') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'instruct','instruction'), FIELD(b.spelling, 'instruct','instruction');

-- 392. instrument 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('instrument','instrumental')
WHERE a.spelling IN ('instrument','instrumental') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'instrument','instrumental'), FIELD(b.spelling, 'instrument','instrumental');

-- 393. insure 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('insure','insurance')
WHERE a.spelling IN ('insure','insurance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'insure','insurance'), FIELD(b.spelling, 'insure','insurance');

-- 394. interact 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('interact','interface')
WHERE a.spelling IN ('interact','interface') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'interact','interface'), FIELD(b.spelling, 'interact','interface');

-- 395. interim 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('interim','intermediate')
WHERE a.spelling IN ('interim','intermediate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'interim','intermediate'), FIELD(b.spelling, 'interim','intermediate');

-- 396. interior 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('interior','internal')
WHERE a.spelling IN ('interior','internal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'interior','internal'), FIELD(b.spelling, 'interior','internal');

-- 397. internet 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('internet','international')
WHERE a.spelling IN ('internet','international') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'internet','international'), FIELD(b.spelling, 'internet','international');

-- 398. interval 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('interval','intermittent')
WHERE a.spelling IN ('interval','intermittent') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'interval','intermittent'), FIELD(b.spelling, 'interval','intermittent');

-- 399. introduce 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('introduce','introduction')
WHERE a.spelling IN ('introduce','introduction') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'introduce','introduction'), FIELD(b.spelling, 'introduce','introduction');

-- 400. invade 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('invade','invasion')
WHERE a.spelling IN ('invade','invasion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'invade','invasion'), FIELD(b.spelling, 'invade','invasion');

-- 401. invent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('invent','invention')
WHERE a.spelling IN ('invent','invention') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'invent','invention'), FIELD(b.spelling, 'invent','invention');

-- 402. invert 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('invert','inverse')
WHERE a.spelling IN ('invert','inverse') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'invert','inverse'), FIELD(b.spelling, 'invert','inverse');

-- 403. invest 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('invest','investment')
WHERE a.spelling IN ('invest','investment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'invest','investment'), FIELD(b.spelling, 'invest','investment');

-- 404. invite 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('invite','invitation')
WHERE a.spelling IN ('invite','invitation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'invite','invitation'), FIELD(b.spelling, 'invite','invitation');

-- 405. join 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('join','joint')
WHERE a.spelling IN ('join','joint') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'join','joint'), FIELD(b.spelling, 'join','joint');

-- 406. judge 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('judge','judgement')
WHERE a.spelling IN ('judge','judgement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'judge','judgement'), FIELD(b.spelling, 'judge','judgement');

-- 407. just 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('just','justice')
WHERE a.spelling IN ('just','justice') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'just','justice'), FIELD(b.spelling, 'just','justice');

-- 408. kind 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('kind','kindness')
WHERE a.spelling IN ('kind','kindness') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'kind','kindness'), FIELD(b.spelling, 'kind','kindness');

-- 409. know 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('know','knowledge')
WHERE a.spelling IN ('know','knowledge') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'know','knowledge'), FIELD(b.spelling, 'know','knowledge');

-- 410. landlady 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('landlady','landlord')
WHERE a.spelling IN ('landlady','landlord') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'landlady','landlord'), FIELD(b.spelling, 'landlady','landlord');

-- 411. large 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('large','largely')
WHERE a.spelling IN ('large','largely') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'large','largely'), FIELD(b.spelling, 'large','largely');

-- 412. laugh 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('laugh','laughter')
WHERE a.spelling IN ('laugh','laughter') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'laugh','laughter'), FIELD(b.spelling, 'laugh','laughter');

-- 413. liable 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('liable','liability')
WHERE a.spelling IN ('liable','liability') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'liable','liability'), FIELD(b.spelling, 'liable','liability');

-- 414. liberal 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('liberal','liberty')
WHERE a.spelling IN ('liberal','liberty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'liberal','liberty'), FIELD(b.spelling, 'liberal','liberty');

-- 415. library 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('library','librarian')
WHERE a.spelling IN ('library','librarian') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'library','librarian'), FIELD(b.spelling, 'library','librarian');

-- 416. life 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('life','lifetime')
WHERE a.spelling IN ('life','lifetime') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'life','lifetime'), FIELD(b.spelling, 'life','lifetime');

-- 417. literary 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('literary','literature')
WHERE a.spelling IN ('literary','literature') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'literary','literature'), FIELD(b.spelling, 'literary','literature');

-- 418. logic 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('logic','logical')
WHERE a.spelling IN ('logic','logical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'logic','logical'), FIELD(b.spelling, 'logic','logical');

-- 419. love 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('love','lover')
WHERE a.spelling IN ('love','lover') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'love','lover'), FIELD(b.spelling, 'love','lover');

-- 420. loyal 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('loyal','loyalty')
WHERE a.spelling IN ('loyal','loyalty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'loyal','loyalty'), FIELD(b.spelling, 'loyal','loyalty');

-- 421. luck 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('luck','lucky')
WHERE a.spelling IN ('luck','lucky') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'luck','lucky'), FIELD(b.spelling, 'luck','lucky');

-- 422. machine 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('machine','machinery')
WHERE a.spelling IN ('machine','machinery') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'machine','machinery'), FIELD(b.spelling, 'machine','machinery');

-- 423. maid 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('maid','maiden')
WHERE a.spelling IN ('maid','maiden') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'maid','maiden'), FIELD(b.spelling, 'maid','maiden');

-- 424. maintain 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('maintain','maintenance')
WHERE a.spelling IN ('maintain','maintenance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'maintain','maintenance'), FIELD(b.spelling, 'maintain','maintenance');

-- 425. major 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('major','majority')
WHERE a.spelling IN ('major','majority') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'major','majority'), FIELD(b.spelling, 'major','majority');

-- 426. margin 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('margin','marginal')
WHERE a.spelling IN ('margin','marginal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'margin','marginal'), FIELD(b.spelling, 'margin','marginal');

-- 427. mass 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('mass','massive')
WHERE a.spelling IN ('mass','massive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'mass','massive'), FIELD(b.spelling, 'mass','massive');

-- 428. maths 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('maths','mathematical')
WHERE a.spelling IN ('maths','mathematical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'maths','mathematical'), FIELD(b.spelling, 'maths','mathematical');

-- 429. meantime 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('meantime','meanwhile')
WHERE a.spelling IN ('meantime','meanwhile') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'meantime','meanwhile'), FIELD(b.spelling, 'meantime','meanwhile');

-- 430. mechanism 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('mechanism','mechanical')
WHERE a.spelling IN ('mechanism','mechanical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'mechanism','mechanical'), FIELD(b.spelling, 'mechanism','mechanical');

-- 431. medical 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('medical','medicine')
WHERE a.spelling IN ('medical','medicine') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'medical','medicine'), FIELD(b.spelling, 'medical','medicine');

-- 432. meditate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('meditate','meditation')
WHERE a.spelling IN ('meditate','meditation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'meditate','meditation'), FIELD(b.spelling, 'meditate','meditation');

-- 433. member 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('member','membership')
WHERE a.spelling IN ('member','membership') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'member','membership'), FIELD(b.spelling, 'member','membership');

-- 434. memory 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('memory','memorial')
WHERE a.spelling IN ('memory','memorial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'memory','memorial'), FIELD(b.spelling, 'memory','memorial');

-- 435. mere 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('mere','merely')
WHERE a.spelling IN ('mere','merely') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'mere','merely'), FIELD(b.spelling, 'mere','merely');

-- 436. million 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('million','millionaire')
WHERE a.spelling IN ('million','millionaire') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'million','millionaire'), FIELD(b.spelling, 'million','millionaire');

-- 437. misery 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('misery','miserable')
WHERE a.spelling IN ('misery','miserable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'misery','miserable'), FIELD(b.spelling, 'misery','miserable');

-- 438. miss 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('miss','missing')
WHERE a.spelling IN ('miss','missing') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'miss','missing'), FIELD(b.spelling, 'miss','missing');

-- 439. mobile 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('mobile','mobilize')
WHERE a.spelling IN ('mobile','mobilize') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'mobile','mobilize'), FIELD(b.spelling, 'mobile','mobilize');

-- 440. modern 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('modern','modernization')
WHERE a.spelling IN ('modern','modernization') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'modern','modernization'), FIELD(b.spelling, 'modern','modernization');

-- 441. modest 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('modest','moderate')
WHERE a.spelling IN ('modest','moderate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'modest','moderate'), FIELD(b.spelling, 'modest','moderate');

-- 442. moist 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('moist','moisture')
WHERE a.spelling IN ('moist','moisture') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'moist','moisture'), FIELD(b.spelling, 'moist','moisture');

-- 443. money 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('money','monetary')
WHERE a.spelling IN ('money','monetary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'money','monetary'), FIELD(b.spelling, 'money','monetary');

-- 444. moral 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('moral','morality')
WHERE a.spelling IN ('moral','morality') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'moral','morality'), FIELD(b.spelling, 'moral','morality');

-- 445. move 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('move','movement')
WHERE a.spelling IN ('move','movement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'move','movement'), FIELD(b.spelling, 'move','movement');

-- 446. multiple 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('multiple','multiply')
WHERE a.spelling IN ('multiple','multiply') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'multiple','multiply'), FIELD(b.spelling, 'multiple','multiply');

-- 447. muscle 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('muscle','muscular')
WHERE a.spelling IN ('muscle','muscular') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'muscle','muscular'), FIELD(b.spelling, 'muscle','muscular');

-- 448. mystery 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('mystery','mysterious')
WHERE a.spelling IN ('mystery','mysterious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'mystery','mysterious'), FIELD(b.spelling, 'mystery','mysterious');

-- 449. nature 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('nature','natural')
WHERE a.spelling IN ('nature','natural') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'nature','natural'), FIELD(b.spelling, 'nature','natural');

-- 450. near 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('near','nearby')
WHERE a.spelling IN ('near','nearby') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'near','nearby'), FIELD(b.spelling, 'near','nearby');

-- 451. neglect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('neglect','negligible')
WHERE a.spelling IN ('neglect','negligible') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'neglect','negligible'), FIELD(b.spelling, 'neglect','negligible');

-- 452. neighbor 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('neighbor','neighborhood')
WHERE a.spelling IN ('neighbor','neighborhood') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'neighbor','neighborhood'), FIELD(b.spelling, 'neighbor','neighborhood');

-- 453. nerve 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('nerve','nervous')
WHERE a.spelling IN ('nerve','nervous') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'nerve','nervous'), FIELD(b.spelling, 'nerve','nervous');

-- 454. noise 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('noise','noisy')
WHERE a.spelling IN ('noise','noisy') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'noise','noisy'), FIELD(b.spelling, 'noise','noisy');

-- 455. normal 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('normal','normalization')
WHERE a.spelling IN ('normal','normalization') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'normal','normalization'), FIELD(b.spelling, 'normal','normalization');

-- 456. note 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('note','notebook')
WHERE a.spelling IN ('note','notebook') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'note','notebook'), FIELD(b.spelling, 'note','notebook');

-- 457. novel 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('novel','novelty')
WHERE a.spelling IN ('novel','novelty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'novel','novelty'), FIELD(b.spelling, 'novel','novelty');

-- 458. nuclear 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('nuclear','nucleus')
WHERE a.spelling IN ('nuclear','nucleus') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'nuclear','nucleus'), FIELD(b.spelling, 'nuclear','nucleus');

-- 459. obedient 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('obedient','obedience')
WHERE a.spelling IN ('obedient','obedience') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'obedient','obedience'), FIELD(b.spelling, 'obedient','obedience');

-- 460. observe 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('observe','observation')
WHERE a.spelling IN ('observe','observation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'observe','observation'), FIELD(b.spelling, 'observe','observation');

-- 461. occasion 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('occasion','occasional')
WHERE a.spelling IN ('occasion','occasional') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'occasion','occasional'), FIELD(b.spelling, 'occasion','occasional');

-- 462. occupy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('occupy','occupation')
WHERE a.spelling IN ('occupy','occupation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'occupy','occupation'), FIELD(b.spelling, 'occupy','occupation');

-- 463. occur 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('occur','occurrence')
WHERE a.spelling IN ('occur','occurrence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'occur','occurrence'), FIELD(b.spelling, 'occur','occurrence');

-- 464. offend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('offend','offensive')
WHERE a.spelling IN ('offend','offensive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'offend','offensive'), FIELD(b.spelling, 'offend','offensive');

-- 465. open 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('open','opening')
WHERE a.spelling IN ('open','opening') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'open','opening'), FIELD(b.spelling, 'open','opening');

-- 466. order 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('order','orderly')
WHERE a.spelling IN ('order','orderly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'order','orderly'), FIELD(b.spelling, 'order','orderly');

-- 467. overturn 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('overturn','overthrow')
WHERE a.spelling IN ('overturn','overthrow') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'overturn','overthrow'), FIELD(b.spelling, 'overturn','overthrow');

-- 468. overwhelm 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('overwhelm','overwhelming')
WHERE a.spelling IN ('overwhelm','overwhelming') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'overwhelm','overwhelming'), FIELD(b.spelling, 'overwhelm','overwhelming');

-- 469. owner 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('owner','ownership')
WHERE a.spelling IN ('owner','ownership') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'owner','ownership'), FIELD(b.spelling, 'owner','ownership');

-- 470. pain 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('pain','painful')
WHERE a.spelling IN ('pain','painful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'pain','painful'), FIELD(b.spelling, 'pain','painful');

-- 471. paint 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('paint','painting')
WHERE a.spelling IN ('paint','painting') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'paint','painting'), FIELD(b.spelling, 'paint','painting');

-- 472. patient 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('patient','patience')
WHERE a.spelling IN ('patient','patience') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'patient','patience'), FIELD(b.spelling, 'patient','patience');

-- 473. peace 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('peace','peaceful')
WHERE a.spelling IN ('peace','peaceful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'peace','peaceful'), FIELD(b.spelling, 'peace','peaceful');

-- 474. percent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('percent','percentage')
WHERE a.spelling IN ('percent','percentage') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'percent','percentage'), FIELD(b.spelling, 'percent','percentage');

-- 475. period 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('period','periodical')
WHERE a.spelling IN ('period','periodical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'period','periodical'), FIELD(b.spelling, 'period','periodical');

-- 476. permit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('permit','permission')
WHERE a.spelling IN ('permit','permission') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'permit','permission'), FIELD(b.spelling, 'permit','permission');

-- 477. persist 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('persist','persevere')
WHERE a.spelling IN ('persist','persevere') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'persist','persevere'), FIELD(b.spelling, 'persist','persevere');

-- 478. persuade 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('persuade','persuasion')
WHERE a.spelling IN ('persuade','persuasion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'persuade','persuasion'), FIELD(b.spelling, 'persuade','persuasion');

-- 479. philosophy 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('philosophy','philosopher')
WHERE a.spelling IN ('philosophy','philosopher') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'philosophy','philosopher'), FIELD(b.spelling, 'philosophy','philosopher');

-- 480. plan 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('plan','plane')
WHERE a.spelling IN ('plan','plane') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'plan','plane'), FIELD(b.spelling, 'plan','plane');

-- 481. play 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('play','playground')
WHERE a.spelling IN ('play','playground') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'play','playground'), FIELD(b.spelling, 'play','playground');

-- 482. plea 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('plea','plead')
WHERE a.spelling IN ('plea','plead') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'plea','plead'), FIELD(b.spelling, 'plea','plead');

-- 483. plenty 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('plenty','plentiful')
WHERE a.spelling IN ('plenty','plentiful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'plenty','plentiful'), FIELD(b.spelling, 'plenty','plentiful');

-- 484. police 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('police','policeman')
WHERE a.spelling IN ('police','policeman') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'police','policeman'), FIELD(b.spelling, 'police','policeman');

-- 485. pollute 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('pollute','pollution')
WHERE a.spelling IN ('pollute','pollution') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'pollute','pollution'), FIELD(b.spelling, 'pollute','pollution');

-- 486. possess 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('possess','possession')
WHERE a.spelling IN ('possess','possession') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'possess','possession'), FIELD(b.spelling, 'possess','possession');

-- 487. pray 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('pray','prayer')
WHERE a.spelling IN ('pray','prayer') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'pray','prayer'), FIELD(b.spelling, 'pray','prayer');

-- 488. precise 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('precise','precision')
WHERE a.spelling IN ('precise','precision') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'precise','precision'), FIELD(b.spelling, 'precise','precision');

-- 489. prepare 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('prepare','preparation')
WHERE a.spelling IN ('prepare','preparation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'prepare','preparation'), FIELD(b.spelling, 'prepare','preparation');

-- 490. press 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('press','pressure')
WHERE a.spelling IN ('press','pressure') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'press','pressure'), FIELD(b.spelling, 'press','pressure');

-- 491. pretend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('pretend','pretext')
WHERE a.spelling IN ('pretend','pretext') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'pretend','pretext'), FIELD(b.spelling, 'pretend','pretext');

-- 492. prevail 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('prevail','prevalent')
WHERE a.spelling IN ('prevail','prevalent') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'prevail','prevalent'), FIELD(b.spelling, 'prevail','prevalent');

-- 493. prime 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('prime','primary')
WHERE a.spelling IN ('prime','primary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'prime','primary'), FIELD(b.spelling, 'prime','primary');

-- 494. prior 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('prior','priority')
WHERE a.spelling IN ('prior','priority') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'prior','priority'), FIELD(b.spelling, 'prior','priority');

-- 495. profession 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('profession','professional')
WHERE a.spelling IN ('profession','professional') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'profession','professional'), FIELD(b.spelling, 'profession','professional');

-- 496. profit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('profit','profitable')
WHERE a.spelling IN ('profit','profitable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'profit','profitable'), FIELD(b.spelling, 'profit','profitable');

-- 497. progress 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('progress','progressive')
WHERE a.spelling IN ('progress','progressive') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'progress','progressive'), FIELD(b.spelling, 'progress','progressive');

-- 498. project 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('project','projector')
WHERE a.spelling IN ('project','projector') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'project','projector'), FIELD(b.spelling, 'project','projector');

-- 499. promise 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('promise','promising')
WHERE a.spelling IN ('promise','promising') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'promise','promising'), FIELD(b.spelling, 'promise','promising');

-- 500. prompt 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('prompt','promote')
WHERE a.spelling IN ('prompt','promote') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'prompt','promote'), FIELD(b.spelling, 'prompt','promote');

-- 501. provide 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('provide','provision')
WHERE a.spelling IN ('provide','provision') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'provide','provision'), FIELD(b.spelling, 'provide','provision');

-- 502. public 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('public','publicity')
WHERE a.spelling IN ('public','publicity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'public','publicity'), FIELD(b.spelling, 'public','publicity');

-- 503. publish 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('publish','publication')
WHERE a.spelling IN ('publish','publication') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'publish','publication'), FIELD(b.spelling, 'publish','publication');

-- 504. pursue 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('pursue','pursuit')
WHERE a.spelling IN ('pursue','pursuit') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'pursue','pursuit'), FIELD(b.spelling, 'pursue','pursuit');

-- 505. qualify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('qualify','qualification')
WHERE a.spelling IN ('qualify','qualification') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'qualify','qualification'), FIELD(b.spelling, 'qualify','qualification');

-- 506. rail 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('rail','railroad')
WHERE a.spelling IN ('rail','railroad') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'rail','railroad'), FIELD(b.spelling, 'rail','railroad');

-- 507. rare 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('rare','rarely')
WHERE a.spelling IN ('rare','rarely') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'rare','rarely'), FIELD(b.spelling, 'rare','rarely');

-- 508. rebel 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('rebel','rebellion')
WHERE a.spelling IN ('rebel','rebellion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'rebel','rebellion'), FIELD(b.spelling, 'rebel','rebellion');

-- 509. recognize 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('recognize','recognition')
WHERE a.spelling IN ('recognize','recognition') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'recognize','recognition'), FIELD(b.spelling, 'recognize','recognition');

-- 510. record 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('record','recorder')
WHERE a.spelling IN ('record','recorder') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'record','recorder'), FIELD(b.spelling, 'record','recorder');

-- 511. recover 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('recover','recovery')
WHERE a.spelling IN ('recover','recovery') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'recover','recovery'), FIELD(b.spelling, 'recover','recovery');

-- 512. reduce 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('reduce','reduction')
WHERE a.spelling IN ('reduce','reduction') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'reduce','reduction'), FIELD(b.spelling, 'reduce','reduction');

-- 513. refer 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('refer','reference')
WHERE a.spelling IN ('refer','reference') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'refer','reference'), FIELD(b.spelling, 'refer','reference');

-- 514. reflect 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('reflect','reflection')
WHERE a.spelling IN ('reflect','reflection') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'reflect','reflection'), FIELD(b.spelling, 'reflect','reflection');

-- 515. refresh 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('refresh','refreshment')
WHERE a.spelling IN ('refresh','refreshment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'refresh','refreshment'), FIELD(b.spelling, 'refresh','refreshment');

-- 516. refuge 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('refuge','refugee')
WHERE a.spelling IN ('refuge','refugee') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'refuge','refugee'), FIELD(b.spelling, 'refuge','refugee');

-- 517. refuse 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('refuse','refusal')
WHERE a.spelling IN ('refuse','refusal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'refuse','refusal'), FIELD(b.spelling, 'refuse','refusal');

-- 518. regulate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('regulate','regulation')
WHERE a.spelling IN ('regulate','regulation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'regulate','regulation'), FIELD(b.spelling, 'regulate','regulation');

-- 519. reliable 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('reliable','reliance')
WHERE a.spelling IN ('reliable','reliance') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'reliable','reliance'), FIELD(b.spelling, 'reliable','reliance');

-- 520. relief 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('relief','relieve')
WHERE a.spelling IN ('relief','relieve') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'relief','relieve'), FIELD(b.spelling, 'relief','relieve');

-- 521. religion 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('religion','religious')
WHERE a.spelling IN ('religion','religious') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'religion','religious'), FIELD(b.spelling, 'religion','religious');

-- 522. remark 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('remark','remarkable')
WHERE a.spelling IN ('remark','remarkable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'remark','remarkable'), FIELD(b.spelling, 'remark','remarkable');

-- 523. remove 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('remove','removal')
WHERE a.spelling IN ('remove','removal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'remove','removal'), FIELD(b.spelling, 'remove','removal');

-- 524. replace 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('replace','replacement')
WHERE a.spelling IN ('replace','replacement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'replace','replacement'), FIELD(b.spelling, 'replace','replacement');

-- 525. report 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('report','reporter')
WHERE a.spelling IN ('report','reporter') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'report','reporter'), FIELD(b.spelling, 'report','reporter');

-- 526. represent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('represent','representative')
WHERE a.spelling IN ('represent','representative') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'represent','representative'), FIELD(b.spelling, 'represent','representative');

-- 527. republic 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('republic','republican')
WHERE a.spelling IN ('republic','republican') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'republic','republican'), FIELD(b.spelling, 'republic','republican');

-- 528. reserve 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('reserve','reservation')
WHERE a.spelling IN ('reserve','reservation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'reserve','reservation'), FIELD(b.spelling, 'reserve','reservation');

-- 529. respond 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('respond','response')
WHERE a.spelling IN ('respond','response') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'respond','response'), FIELD(b.spelling, 'respond','response');

-- 530. responsible 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('responsible','responsibility')
WHERE a.spelling IN ('responsible','responsibility') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'responsible','responsibility'), FIELD(b.spelling, 'responsible','responsibility');

-- 531. rest 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('rest','restless')
WHERE a.spelling IN ('rest','restless') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'rest','restless'), FIELD(b.spelling, 'rest','restless');

-- 532. restrain 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('restrain','restraint')
WHERE a.spelling IN ('restrain','restraint') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'restrain','restraint'), FIELD(b.spelling, 'restrain','restraint');

-- 533. result 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('result','resultant')
WHERE a.spelling IN ('result','resultant') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'result','resultant'), FIELD(b.spelling, 'result','resultant');

-- 534. reveal 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('reveal','revelation')
WHERE a.spelling IN ('reveal','revelation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'reveal','revelation'), FIELD(b.spelling, 'reveal','revelation');

-- 535. romance 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('romance','romantic')
WHERE a.spelling IN ('romance','romantic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'romance','romantic'), FIELD(b.spelling, 'romance','romantic');

-- 536. rotary 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('rotary','rotate')
WHERE a.spelling IN ('rotary','rotate') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'rotary','rotate'), FIELD(b.spelling, 'rotary','rotate');

-- 537. royal 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('royal','royalty')
WHERE a.spelling IN ('royal','royalty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'royal','royalty'), FIELD(b.spelling, 'royal','royalty');

-- 538. rule 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('rule','ruler')
WHERE a.spelling IN ('rule','ruler') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'rule','ruler'), FIELD(b.spelling, 'rule','ruler');

-- 539. scene 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('scene','scenery')
WHERE a.spelling IN ('scene','scenery') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'scene','scenery'), FIELD(b.spelling, 'scene','scenery');

-- 540. second 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('second','secondary')
WHERE a.spelling IN ('second','secondary') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'second','secondary'), FIELD(b.spelling, 'second','secondary');

-- 541. sector 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('sector','section')
WHERE a.spelling IN ('sector','section') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'sector','section'), FIELD(b.spelling, 'sector','section');

-- 542. secure 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('secure','security')
WHERE a.spelling IN ('secure','security') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'secure','security'), FIELD(b.spelling, 'secure','security');

-- 543. select 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('select','selection')
WHERE a.spelling IN ('select','selection') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'select','selection'), FIELD(b.spelling, 'select','selection');

-- 544. senate 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('senate','senator')
WHERE a.spelling IN ('senate','senator') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'senate','senator'), FIELD(b.spelling, 'senate','senator');

-- 545. sense 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('sense','sensation')
WHERE a.spelling IN ('sense','sensation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'sense','sensation'), FIELD(b.spelling, 'sense','sensation');

-- 546. serial 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('serial','series')
WHERE a.spelling IN ('serial','series') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'serial','series'), FIELD(b.spelling, 'serial','series');

-- 547. serve 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('serve','service')
WHERE a.spelling IN ('serve','service') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'serve','service'), FIELD(b.spelling, 'serve','service');

-- 548. settle 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('settle','settlement')
WHERE a.spelling IN ('settle','settlement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'settle','settlement'), FIELD(b.spelling, 'settle','settlement');

-- 549. shade 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('shade','shadow')
WHERE a.spelling IN ('shade','shadow') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'shade','shadow'), FIELD(b.spelling, 'shade','shadow');

-- 550. ship 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('ship','shipment')
WHERE a.spelling IN ('ship','shipment') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'ship','shipment'), FIELD(b.spelling, 'ship','shipment');

-- 551. short 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('short','shortage')
WHERE a.spelling IN ('short','shortage') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'short','shortage'), FIELD(b.spelling, 'short','shortage');

-- 552. shut 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('shut','shutter')
WHERE a.spelling IN ('shut','shutter') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'shut','shutter'), FIELD(b.spelling, 'shut','shutter');

-- 553. side 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('side','sideways')
WHERE a.spelling IN ('side','sideways') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'side','sideways'), FIELD(b.spelling, 'side','sideways');

-- 554. sign 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('sign','signature')
WHERE a.spelling IN ('sign','signature') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'sign','signature'), FIELD(b.spelling, 'sign','signature');

-- 555. silent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('silent','silence')
WHERE a.spelling IN ('silent','silence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'silent','silence'), FIELD(b.spelling, 'silent','silence');

-- 556. someone 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('someone','somebody')
WHERE a.spelling IN ('someone','somebody') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'someone','somebody'), FIELD(b.spelling, 'someone','somebody');

-- 557. spaceship 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('spaceship','spacecraft')
WHERE a.spelling IN ('spaceship','spacecraft') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'spaceship','spacecraft'), FIELD(b.spelling, 'spaceship','spacecraft');

-- 558. spark 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('spark','sparkle')
WHERE a.spelling IN ('spark','sparkle') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'spark','sparkle'), FIELD(b.spelling, 'spark','sparkle');

-- 559. speak 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('speak','speaker')
WHERE a.spelling IN ('speak','speaker') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'speak','speaker'), FIELD(b.spelling, 'speak','speaker');

-- 560. specify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('specify','specification')
WHERE a.spelling IN ('specify','specification') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'specify','specification'), FIELD(b.spelling, 'specify','specification');

-- 561. spectacle 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('spectacle','spectacular')
WHERE a.spelling IN ('spectacle','spectacular') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'spectacle','spectacular'), FIELD(b.spelling, 'spectacle','spectacular');

-- 562. spell 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('spell','spelling')
WHERE a.spelling IN ('spell','spelling') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'spell','spelling'), FIELD(b.spelling, 'spell','spelling');

-- 563. spirit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('spirit','spiritual')
WHERE a.spelling IN ('spirit','spiritual') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'spirit','spiritual'), FIELD(b.spelling, 'spirit','spiritual');

-- 564. sport 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('sport','sportsman')
WHERE a.spelling IN ('sport','sportsman') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'sport','sportsman'), FIELD(b.spelling, 'sport','sportsman');

-- 565. stable 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('stable','stability')
WHERE a.spelling IN ('stable','stability') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'stable','stability'), FIELD(b.spelling, 'stable','stability');

-- 566. stair 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('stair','staircase')
WHERE a.spelling IN ('stair','staircase') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'stair','staircase'), FIELD(b.spelling, 'stair','staircase');

-- 567. stand 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('stand','standpoint')
WHERE a.spelling IN ('stand','standpoint') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'stand','standpoint'), FIELD(b.spelling, 'stand','standpoint');

-- 568. start 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('start','startle')
WHERE a.spelling IN ('start','startle') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'start','startle'), FIELD(b.spelling, 'start','startle');

-- 569. state 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('state','statement')
WHERE a.spelling IN ('state','statement') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'state','statement'), FIELD(b.spelling, 'state','statement');

-- 570. status 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('status','station')
WHERE a.spelling IN ('status','station') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'status','station'), FIELD(b.spelling, 'status','station');

-- 571. store 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('store','storage')
WHERE a.spelling IN ('store','storage') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'store','storage'), FIELD(b.spelling, 'store','storage');

-- 572. straight 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('straight','straightforward')
WHERE a.spelling IN ('straight','straightforward') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'straight','straightforward'), FIELD(b.spelling, 'straight','straightforward');

-- 573. strange 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('strange','stranger')
WHERE a.spelling IN ('strange','stranger') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'strange','stranger'), FIELD(b.spelling, 'strange','stranger');

-- 574. strip 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('strip','stripe')
WHERE a.spelling IN ('strip','stripe') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'strip','stripe'), FIELD(b.spelling, 'strip','stripe');

-- 575. study 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('study','student')
WHERE a.spelling IN ('study','student') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'study','student'), FIELD(b.spelling, 'study','student');

-- 576. substance 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('substance','substantial')
WHERE a.spelling IN ('substance','substantial') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'substance','substantial'), FIELD(b.spelling, 'substance','substantial');

-- 577. suffice 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('suffice','sufficient')
WHERE a.spelling IN ('suffice','sufficient') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'suffice','sufficient'), FIELD(b.spelling, 'suffice','sufficient');

-- 578. suggest 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('suggest','suggestion')
WHERE a.spelling IN ('suggest','suggestion') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'suggest','suggestion'), FIELD(b.spelling, 'suggest','suggestion');

-- 579. summary 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('summary','summarize')
WHERE a.spelling IN ('summary','summarize') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'summary','summarize'), FIELD(b.spelling, 'summary','summarize');

-- 580. surgeon 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('surgeon','surgery')
WHERE a.spelling IN ('surgeon','surgery') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'surgeon','surgery'), FIELD(b.spelling, 'surgeon','surgery');

-- 581. survive 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('survive','survival')
WHERE a.spelling IN ('survive','survival') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'survive','survival'), FIELD(b.spelling, 'survive','survival');

-- 582. synthesis 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('synthesis','synthetic')
WHERE a.spelling IN ('synthesis','synthetic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'synthesis','synthetic'), FIELD(b.spelling, 'synthesis','synthetic');

-- 583. system 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('system','systematic')
WHERE a.spelling IN ('system','systematic') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'system','systematic'), FIELD(b.spelling, 'system','systematic');

-- 584. teach 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('teach','teacher')
WHERE a.spelling IN ('teach','teacher') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'teach','teacher'), FIELD(b.spelling, 'teach','teacher');

-- 585. tempt 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tempt','temptation')
WHERE a.spelling IN ('tempt','temptation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tempt','temptation'), FIELD(b.spelling, 'tempt','temptation');

-- 586. tend 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tend','tendency')
WHERE a.spelling IN ('tend','tendency') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tend','tendency'), FIELD(b.spelling, 'tend','tendency');

-- 587. tense 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tense','tension')
WHERE a.spelling IN ('tense','tension') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tense','tension'), FIELD(b.spelling, 'tense','tension');

-- 588. testify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('testify','testimony')
WHERE a.spelling IN ('testify','testimony') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'testify','testimony'), FIELD(b.spelling, 'testify','testimony');

-- 589. text 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('text','textbook')
WHERE a.spelling IN ('text','textbook') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'text','textbook'), FIELD(b.spelling, 'text','textbook');

-- 590. their 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('their','theirs')
WHERE a.spelling IN ('their','theirs') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'their','theirs'), FIELD(b.spelling, 'their','theirs');

-- 591. theory 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('theory','theoretical')
WHERE a.spelling IN ('theory','theoretical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'theory','theoretical'), FIELD(b.spelling, 'theory','theoretical');

-- 592. thirst 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('thirst','thirsty')
WHERE a.spelling IN ('thirst','thirsty') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'thirst','thirsty'), FIELD(b.spelling, 'thirst','thirsty');

-- 593. thought 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('thought','thoughtful')
WHERE a.spelling IN ('thought','thoughtful') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'thought','thoughtful'), FIELD(b.spelling, 'thought','thoughtful');

-- 594. threat 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('threat','threaten')
WHERE a.spelling IN ('threat','threaten') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'threat','threaten'), FIELD(b.spelling, 'threat','threaten');

-- 595. through 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('through','throughout')
WHERE a.spelling IN ('through','throughout') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'through','throughout'), FIELD(b.spelling, 'through','throughout');

-- 596. tour 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tour','tourist')
WHERE a.spelling IN ('tour','tourist') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tour','tourist'), FIELD(b.spelling, 'tour','tourist');

-- 597. trace 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('trace','track')
WHERE a.spelling IN ('trace','track') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'trace','track'), FIELD(b.spelling, 'trace','track');

-- 598. tragic 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tragic','tragedy')
WHERE a.spelling IN ('tragic','tragedy') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tragic','tragedy'), FIELD(b.spelling, 'tragic','tragedy');

-- 599. train 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('train','training')
WHERE a.spelling IN ('train','training') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'train','training'), FIELD(b.spelling, 'train','training');

-- 600. transfer 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('transfer','transplant')
WHERE a.spelling IN ('transfer','transplant') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'transfer','transplant'), FIELD(b.spelling, 'transfer','transplant');

-- 601. transmit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('transmit','transmission')
WHERE a.spelling IN ('transmit','transmission') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'transmit','transmission'), FIELD(b.spelling, 'transmit','transmission');

-- 602. tropic 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('tropic','tropical')
WHERE a.spelling IN ('tropic','tropical') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'tropic','tropical'), FIELD(b.spelling, 'tropic','tropical');

-- 603. trouble 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('trouble','troublesome')
WHERE a.spelling IN ('trouble','troublesome') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'trouble','troublesome'), FIELD(b.spelling, 'trouble','troublesome');

-- 604. type 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('type','typewriter')
WHERE a.spelling IN ('type','typewriter') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'type','typewriter'), FIELD(b.spelling, 'type','typewriter');

-- 605. underlie 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('underlie','undermine')
WHERE a.spelling IN ('underlie','undermine') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'underlie','undermine'), FIELD(b.spelling, 'underlie','undermine');

-- 606. understand 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('understand','understanding')
WHERE a.spelling IN ('understand','understanding') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'understand','understanding'), FIELD(b.spelling, 'understand','understanding');

-- 607. unify 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('unify','uniform')
WHERE a.spelling IN ('unify','uniform') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'unify','uniform'), FIELD(b.spelling, 'unify','uniform');

-- 608. unite 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('unite','unity')
WHERE a.spelling IN ('unite','unity') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'unite','unity'), FIELD(b.spelling, 'unite','unity');

-- 609. universe 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('universe','universal')
WHERE a.spelling IN ('universe','universal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'universe','universal'), FIELD(b.spelling, 'universe','universal');

-- 610. usual 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('usual','usually')
WHERE a.spelling IN ('usual','usually') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'usual','usually'), FIELD(b.spelling, 'usual','usually');

-- 611. value 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('value','valuable')
WHERE a.spelling IN ('value','valuable') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'value','valuable'), FIELD(b.spelling, 'value','valuable');

-- 612. vegetable 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('vegetable','vegetation')
WHERE a.spelling IN ('vegetable','vegetation') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'vegetable','vegetation'), FIELD(b.spelling, 'vegetable','vegetation');

-- 613. verb 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('verb','verbal')
WHERE a.spelling IN ('verb','verbal') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'verb','verbal'), FIELD(b.spelling, 'verb','verbal');

-- 614. violent 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('violent','violence')
WHERE a.spelling IN ('violent','violence') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'violent','violence'), FIELD(b.spelling, 'violent','violence');

-- 615. visit 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('visit','visitor')
WHERE a.spelling IN ('visit','visitor') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'visit','visitor'), FIELD(b.spelling, 'visit','visitor');

-- 616. voluntary 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('voluntary','volunteer')
WHERE a.spelling IN ('voluntary','volunteer') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'voluntary','volunteer'), FIELD(b.spelling, 'voluntary','volunteer');

-- 617. waiter 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('waiter','waitress')
WHERE a.spelling IN ('waiter','waitress') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'waiter','waitress'), FIELD(b.spelling, 'waiter','waitress');

-- 618. wake 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('wake','waken')
WHERE a.spelling IN ('wake','waken') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'wake','waken'), FIELD(b.spelling, 'wake','waken');

-- 619. warm 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('warm','warmth')
WHERE a.spelling IN ('warm','warmth') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'warm','warmth'), FIELD(b.spelling, 'warm','warmth');

-- 620. week 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('week','weekly')
WHERE a.spelling IN ('week','weekly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'week','weekly'), FIELD(b.spelling, 'week','weekly');

-- 621. weigh 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('weigh','weight')
WHERE a.spelling IN ('weigh','weight') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'weigh','weight'), FIELD(b.spelling, 'weigh','weight');

-- 622. west 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('west','western')
WHERE a.spelling IN ('west','western') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'west','western'), FIELD(b.spelling, 'west','western');

-- 623. what 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('what','whatever')
WHERE a.spelling IN ('what','whatever') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'what','whatever'), FIELD(b.spelling, 'what','whatever');

-- 624. when 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('when','whenever')
WHERE a.spelling IN ('when','whenever') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'when','whenever'), FIELD(b.spelling, 'when','whenever');

-- 625. where 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('where','wherever')
WHERE a.spelling IN ('where','wherever') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'where','wherever'), FIELD(b.spelling, 'where','wherever');

-- 626. which 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('which','whichever')
WHERE a.spelling IN ('which','whichever') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'which','whichever'), FIELD(b.spelling, 'which','whichever');

-- 627. whole 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('whole','wholly')
WHERE a.spelling IN ('whole','wholly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'whole','wholly'), FIELD(b.spelling, 'whole','wholly');

-- 628. will 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('will','willing')
WHERE a.spelling IN ('will','willing') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'will','willing'), FIELD(b.spelling, 'will','willing');

-- 629. work 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('work','worker')
WHERE a.spelling IN ('work','worker') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'work','worker'), FIELD(b.spelling, 'work','worker');

-- 630. world 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('world','worldwide')
WHERE a.spelling IN ('world','worldwide') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'world','worldwide'), FIELD(b.spelling, 'world','worldwide');

-- 631. write 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('write','writing')
WHERE a.spelling IN ('write','writing') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'write','writing'), FIELD(b.spelling, 'write','writing');

-- 632. year 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('year','yearly')
WHERE a.spelling IN ('year','yearly') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'year','yearly'), FIELD(b.spelling, 'year','yearly');

-- 633. young 家族（2 个）
INSERT IGNORE INTO english_word_related (word_id, related_id)
SELECT a.id, b.id FROM english_word a JOIN english_word b
  ON b.spelling IN ('young','youngster')
WHERE a.spelling IN ('young','youngster') AND a.id <> b.id
ORDER BY FIELD(a.spelling, 'young','youngster'), FIELD(b.spelling, 'young','youngster');

-- 执行后核对（应约 2098 条关联、1443 个词；如之前手动添加过关联，数量会略多）
SELECT COUNT(*) AS related_links, COUNT(DISTINCT word_id) AS words_with_family FROM english_word_related;
