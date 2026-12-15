#include "LkTreeFilterProxyModel.h"

LkTreeFilterProxyModel::LkTreeFilterProxyModel(QObject *parent)
    : QSortFilterProxyModel{parent}
{}

bool LkTreeFilterProxyModel::filterAcceptsRow(int source_row, const QModelIndex &source_parent) const
{
    // 健壮性前置：源模型为空，直接隐藏
    if (!sourceModel()) {
        return false;
    }

    // 搜索文本为空 → 显示所有节点，默认交互逻辑
    const QString search_text = searchText().trimmed();
    if (search_text.isEmpty()) {
        return true;
    }

    // 调用核心递归函数，判断当前行分支下是否有【匹配的叶子节点】
    return hasMatchedLeafNode(source_row, source_parent);
}

// ===================== 核心私有递归函数【必须加const】=====================
// 递归核心逻辑：判断「当前节点所在的分支」中，是否存在【匹配文本的叶子节点】
// 返回值：true = 有匹配的叶子节点 → 当前节点显示；false = 无 → 当前节点隐藏
bool LkTreeFilterProxyModel::hasMatchedLeafNode(int source_row, const QModelIndex &source_parent) const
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

        if (filter_col == -1) {
            // 过滤列=-1：遍历当前叶子节点的所有列，任意一列匹配即生效
            for (int column = 0; column < col_count; ++column) {
                QModelIndex leaf_col_index = src_model->index(source_row, column, source_parent);
                match_text = src_model->data(leaf_col_index, filterRole()).toString().trimmed();

                if (match_text.trimmed().contains(searchText().trimmed(),Qt::CaseInsensitive)) {
                    return true; // 叶子节点匹配，返回true
                }
            }
            return false; // 叶子节点所有列都不匹配，返回false
        } else {
            // 过滤列≠-1：只匹配指定列，列越界则直接不匹配
            if (filter_col < col_count) {
                QModelIndex leaf_col_index = src_model->index(source_row, filter_col, source_parent);
                match_text = src_model->data(leaf_col_index, filterRole()).toString().trimmed();

                return match_text.contains(searchText().trimmed(),Qt::CaseInsensitive);
            }
            return false;
        }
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

void LkTreeFilterProxyModel::updateInvalidateFilter(const QString &newSearchText)
{
    setSearchText(newSearchText);
    QSortFilterProxyModel::invalidateFilter();
}

QString LkTreeFilterProxyModel::searchText() const
{
    return m_searchText;
}

void LkTreeFilterProxyModel::setSearchText(const QString &newSearchText)
{
    if (m_searchText == newSearchText)
        return;
    m_searchText = newSearchText;
    emit searchTextChanged();
}
