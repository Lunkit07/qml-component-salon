#include "LkVagueFilterProxyModel.h"
#include "ChineseToPinyin.h"

bool LkVagueFilterProxyModel::filterAcceptsRow(int source_row, const QModelIndex &source_parent) const
{
    // 健壮性前置：源模型为空，直接隐藏
    if (!sourceModel()) {
        return false;
    }
    const QString search_text = searchText().trimmed();
    if (search_text.isEmpty()) {
        return true;
    }
    // 调用核心递归函数，判断当前行分支下是否有【匹配的叶子节点】
    return hasMatchedLeafNode(source_row, source_parent);
}

bool LkVagueFilterProxyModel::hasMatchedLeafNode(int source_row, const QModelIndex &source_parent) const
{
    QAbstractItemModel *src_model = sourceModel();
    Q_ASSERT_X(src_model, __FUNCTION__, "Source model is null!");

    // 1. 获取当前节点的索引
    QModelIndex current_index = src_model->index(source_row, 0, source_parent);
    // 判断当前节点是否是【叶子节点】：无任何子节点 = 最底层节点
    const bool is_leaf_node = (src_model->rowCount(current_index) == 0);

    // ========== 核心逻辑1：如果是【叶子节点】→ 执行文本匹配，这是唯一的匹配判断处 ==========
    if (is_leaf_node) {
        const int filter_col = filterKeyColumn();
        const int col_count = src_model->columnCount(source_parent);
        QString match_text;

        if (filter_col < col_count) {
            QModelIndex leaf_col_index = src_model->index(source_row, filter_col, source_parent);

            match_text = src_model->data(leaf_col_index, filterRole()).toString().trimmed();
            if (match_text == "") {
                return false;
            }

            QString PinYin = leaf_col_index.data(filterPinYinRole()).toString();
            QString JianPin =leaf_col_index.data(filterJianPinRole()).toString();
            QString ZhMain =leaf_col_index.data(filterZhMainRole()).toString();

            auto filter = searchText().trimmed();
            if(ZhMain.contains(filter.toUpper(),Qt::CaseInsensitive) || JianPin.contains(filter.toUpper(),Qt::CaseInsensitive) ||
                match_text.contains(filter,Qt::CaseInsensitive)) {
                return true;
            } else if(PinYin.contains(filter.toLower(),Qt::CaseInsensitive)) {
                auto searchKey = filter.toLower();
                //TODO 匹配的拼音必须是连续的，且只有最后一个字的拼音可以不完整，其他的拼音必须完全匹配
                for(int i=0;i<match_text.length();i++)
                {
                    auto ss = ChineseToPinyin::getInstance()->zhToPY(QString(match_text[i]));
                    if (searchKey.startsWith(ss)) {
                        return true;
                    }
                }
            } else {
                return false;
            }

        }
        return false;
    }

    // ========== 核心逻辑2：如果是【非叶子节点/父节点】→ 完全忽略自身文本，递归遍历所有子节点 ==========
    const int child_row_count = src_model->rowCount(current_index);
    for (int child_row = 0; child_row < child_row_count; ++child_row) {
        // 递归查找子节点分支下是否有匹配的叶子节点
        if (hasMatchedLeafNode(child_row, current_index)) {
            return true; // 只要子分支里有一个匹配的叶子 → 当前父节点显示
        }
    }

    // ========== 最终兜底：非叶子节点，且所有子分支都无匹配的叶子 → 隐藏当前节点 ==========
    return false;
}

QString LkVagueFilterProxyModel::getHighlightText(const QString& originalText,const QString& filterText,const QString &textPinYin, const QString &textJianPin, const QString &textZhMain) const
{
    QString highlightText;
    auto stext = filterText;
    if(stext == "")
    {
        highlightText = "";
    }
    else if(textJianPin.contains(stext.toUpper()))
    {
        auto indexStart = textJianPin.indexOf(stext.toUpper());
        if(indexStart == -1) {
            highlightText = "";
        } else {
            auto indexEnd = stext.size();
            highlightText = originalText.mid(indexStart,indexEnd);
        }
    }
    else if(textPinYin.contains(stext.toLower()))
    {
        auto searchText = originalText;
        auto searchKey = stext.toLower();
        QString zhText;
        //TODO 匹配的拼音必须是连续的，且只有最后一个字的拼音可以不完整，其他的拼音必须完全匹配
        for(int i=0;i<searchText.length();i++)
        {
            auto ss = ChineseToPinyin::getInstance()->zhToPY(QString(searchText[i]));
            if(searchKey.startsWith(ss))
            {
                zhText.append(searchText[i]);
                searchKey = searchKey.mid(ss.length());
                if(i+1<searchText.length() && ChineseToPinyin::getInstance()->zhToPY(QString(searchText[i+1])).startsWith(searchKey))
                {
                    zhText.append(searchText[i+1]);
                    break;
                }
            }else{
                zhText.clear();
            }
        }
        if(zhText.isEmpty()){
            highlightText = "";
        }else{
            highlightText = zhText;
        }
    }
    else
    {
        highlightText = stext;
    }

    return highlightText;
}

int LkVagueFilterProxyModel::filterPinYinRole() const
{
    return m_filterPinYinRole;
}

void LkVagueFilterProxyModel::setFilterPinYinRole(int newFilterPinYinRole)
{
    m_filterPinYinRole = newFilterPinYinRole;
}

int LkVagueFilterProxyModel::filterJianPinRole() const
{
    return m_filterJianPinRole;
}

void LkVagueFilterProxyModel::setFilterJianPinRole(int newFilterJianPinRole)
{
    m_filterJianPinRole = newFilterJianPinRole;
}

int LkVagueFilterProxyModel::filterZhMainRole() const
{
    return m_filterZhMainRole;
}

void LkVagueFilterProxyModel::setFilterZhMainRole(int newFilterZhMainRole)
{
    m_filterZhMainRole = newFilterZhMainRole;
}
