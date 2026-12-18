enum Algorithm { naiveBayes, decisionTree, knn, kMeans, linearRegression, apriori }

class AlgorithmInfo {
  final Algorithm value;
  final String title;
  final String subtitle;
  final String icon; // Material icon name, resolved in the picker widget

  const AlgorithmInfo(this.value, this.title, this.subtitle, this.icon);
}

const List<AlgorithmInfo> algorithmCatalog = [
  AlgorithmInfo(Algorithm.naiveBayes, 'Naive Bayes',
      'Classifies rows using probability (Gaussian)', 'auto_graph'),
  AlgorithmInfo(Algorithm.decisionTree, 'Decision Tree',
      'Classifies rows with a yes/no question tree (ID3)', 'account_tree'),
  AlgorithmInfo(Algorithm.knn, 'k-Nearest Neighbours',
      'Classifies a row by voting among its closest rows', 'scatter_plot'),
  AlgorithmInfo(Algorithm.kMeans, 'K-Means',
      'Groups rows into clusters that look alike', 'bubble_chart'),
  AlgorithmInfo(Algorithm.linearRegression, 'Linear Regression',
      'Fits a line to predict a number from another', 'show_chart'),
  AlgorithmInfo(Algorithm.apriori, 'Apriori (rules)',
      'Finds "if this, then that" patterns in your columns', 'rule'),
];
