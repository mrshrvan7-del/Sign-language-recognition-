"""
Project Speak: Gesture Recognition ML Module
Integrates with Sign Language Recognition System
Trains and evaluates gesture recognition models
"""

import tensorflow as tf
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
import pickle
import os
from pathlib import Path

print("=" * 60)
print("PROJECT SPEAK - ML MODULE")
print("=" * 60)
print(f"TensorFlow Version: {tf.__version__}")
print(f"Numpy Version: {np.__version__}")
print(f"Pandas Version: {pd.__version__}")
print("=" * 60)


class GestureRecognitionModel:
    """Gesture Recognition ML Model for Project Speak"""
    
    def __init__(self, model_name="project_speak_model", input_size=63, num_classes=26):
        """
        Initialize the gesture recognition model
        
        Args:
            model_name: Name for the model
            input_size: Feature dimension (63 for hand landmarks)
            num_classes: Number of gesture classes (26 for A-Z)
        """
        self.model_name = model_name
        self.input_size = input_size
        self.num_classes = num_classes
        self.model = None
        self.scaler = StandardScaler()
        self.history = None
        self.gesture_labels = [chr(65 + i) for i in range(num_classes)]  # A-Z
        
    def build_model(self, hidden_layers=[128, 64, 32], dropout_rate=0.3, learning_rate=0.001):
        """
        Build neural network architecture
        
        Args:
            hidden_layers: List of hidden layer sizes
            dropout_rate: Dropout regularization rate
            learning_rate: Optimizer learning rate
            
        Returns:
            Compiled Keras model
        """
        print("\n[BUILDING MODEL]")
        print(f"Input Size: {self.input_size}")
        print(f"Hidden Layers: {hidden_layers}")
        print(f"Output Classes: {self.num_classes}")
        print(f"Dropout Rate: {dropout_rate}")
        
        model = tf.keras.Sequential()
        
        # Input layer
        model.add(tf.keras.layers.Dense(hidden_layers[0], activation='relu', input_shape=(self.input_size,)))
        model.add(tf.keras.layers.Dropout(dropout_rate))
        
        # Hidden layers
        for hidden_size in hidden_layers[1:]:
            model.add(tf.keras.layers.Dense(hidden_size, activation='relu'))
            model.add(tf.keras.layers.Dropout(dropout_rate * 0.8))
        
        # Output layer
        model.add(tf.keras.layers.Dense(self.num_classes, activation='softmax'))
        
        # Compile model
        model.compile(
            optimizer=tf.keras.optimizers.Adam(learning_rate=learning_rate),
            loss='categorical_crossentropy',
            metrics=['accuracy']
        )
        
        self.model = model
        print("Model built successfully!")
        return model
    
    def generate_synthetic_data(self, num_samples=100, num_classes=None):
        """
        Generate synthetic training data for testing
        
        Args:
            num_samples: Samples per gesture class
            num_classes: Number of classes (uses self.num_classes if None)
            
        Returns:
            Tuple of (X, y) training data
        """
        if num_classes is None:
            num_classes = self.num_classes
            
        print(f"\n[GENERATING SYNTHETIC DATA]")
        print(f"Samples per class: {num_samples}")
        print(f"Number of classes: {num_classes}")
        
        X = []
        y = []
        
        for class_idx in range(num_classes):
            # Create class-specific distribution
            class_mean = np.random.randn(self.input_size) * 0.1 + (class_idx / num_classes)
            
            for _ in range(num_samples):
                # Add variation
                noise = np.random.randn(self.input_size) * 0.05
                sample = class_mean + noise
                sample = np.clip(sample, 0, 1)
                X.append(sample)
                y.append(class_idx)
        
        X = np.array(X, dtype=np.float32)
        y = np.eye(num_classes)[np.array(y)]  # One-hot encoding
        
        print(f"Generated {len(X)} total samples")
        print(f"Data shape: {X.shape}, Labels shape: {y.shape}")
        
        return X, y
    
    def train(self, X_train, y_train, X_val=None, y_val=None, epochs=50, batch_size=32):
        """
        Train the gesture recognition model
        
        Args:
            X_train: Training features
            y_train: Training labels (one-hot encoded)
            X_val: Validation features
            y_val: Validation labels
            epochs: Number of epochs
            batch_size: Batch size
            
        Returns:
            Training history
        """
        print(f"\n[TRAINING MODEL]")
        print(f"Training samples: {len(X_train)}")
        print(f"Epochs: {epochs}")
        print(f"Batch size: {batch_size}")
        
        # Normalize features
        X_train_scaled = self.scaler.fit_transform(X_train)
        X_val_scaled = None
        if X_val is not None:
            X_val_scaled = self.scaler.transform(X_val)
        
        validation_data = None
        if X_val is not None and y_val is not None:
            validation_data = (X_val_scaled, y_val)
        
        # Train with callbacks
        callbacks = [
            tf.keras.callbacks.EarlyStopping(
                monitor='val_loss' if validation_data else 'loss',
                patience=10,
                restore_best_weights=True
            ),
            tf.keras.callbacks.ReduceLROnPlateau(
                monitor='val_loss' if validation_data else 'loss',
                factor=0.5,
                patience=5,
                min_lr=1e-6
            )
        ]
        
        self.history = self.model.fit(
            X_train_scaled, y_train,
            validation_data=validation_data,
            epochs=epochs,
            batch_size=batch_size,
            callbacks=callbacks,
            verbose=1
        )
        
        print("\nTraining complete!")
        return self.history
    
    def evaluate(self, X_test, y_test):
        """
        Evaluate model on test data
        
        Args:
            X_test: Test features
            y_test: Test labels
        """
        print(f"\n[EVALUATING MODEL]")
        X_test_scaled = self.scaler.transform(X_test)
        
        loss, accuracy = self.model.evaluate(X_test_scaled, y_test, verbose=0)
        print(f"Test Loss: {loss:.4f}")
        print(f"Test Accuracy: {accuracy:.4f}")
        
        return loss, accuracy
    
    def predict(self, features):
        """
        Predict gesture class for features
        
        Args:
            features: Feature vector or batch
            
        Returns:
            Tuple of (predicted_label, confidence)
        """
        if len(features.shape) == 1:
            features = features.reshape(1, -1)
        
        X_scaled = self.scaler.transform(features)
        predictions = self.model.predict(X_scaled, verbose=0)
        
        predicted_class = np.argmax(predictions[0])
        confidence = float(np.max(predictions[0]))
        label = self.gesture_labels[predicted_class]
        
        return label, confidence
    
    def save(self, output_dir="models"):
        """
        Save model and scaler
        
        Args:
            output_dir: Directory to save files
        """
        print(f"\n[SAVING MODEL]")
        os.makedirs(output_dir, exist_ok=True)
        
        model_path = os.path.join(output_dir, f"{self.model_name}.h5")
        scaler_path = os.path.join(output_dir, f"{self.model_name}_scaler.pkl")
        
        self.model.save(model_path)
        print(f"✓ Model saved to: {model_path}")
        
        with open(scaler_path, 'wb') as f:
            pickle.dump(self.scaler, f)
        print(f"✓ Scaler saved to: {scaler_path}")
    
    def load(self, model_dir="models"):
        """
        Load model and scaler
        
        Args:
            model_dir: Directory containing saved files
        """
        print(f"\n[LOADING MODEL]")
        model_path = os.path.join(model_dir, f"{self.model_name}.h5")
        scaler_path = os.path.join(model_dir, f"{self.model_name}_scaler.pkl")
        
        self.model = tf.keras.models.load_model(model_path)
        print(f"✓ Model loaded from: {model_path}")
        
        with open(scaler_path, 'rb') as f:
            self.scaler = pickle.load(f)
        print(f"✓ Scaler loaded from: {scaler_path}")
    
    def plot_training_history(self):
        """Plot training history"""
        if self.history is None:
            print("No training history available")
            return
        
        fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(12, 4))
        
        # Plot loss
        ax1.plot(self.history.history['loss'], label='Training Loss')
        if 'val_loss' in self.history.history:
            ax1.plot(self.history.history['val_loss'], label='Validation Loss')
        ax1.set_title('Model Loss')
        ax1.set_xlabel('Epoch')
        ax1.set_ylabel('Loss')
        ax1.legend()
        ax1.grid(True)
        
        # Plot accuracy
        ax2.plot(self.history.history['accuracy'], label='Training Accuracy')
        if 'val_accuracy' in self.history.history:
            ax2.plot(self.history.history['val_accuracy'], label='Validation Accuracy')
        ax2.set_title('Model Accuracy')
        ax2.set_xlabel('Epoch')
        ax2.set_ylabel('Accuracy')
        ax2.legend()
        ax2.grid(True)
        
        plt.tight_layout()
        plt.savefig('training_history.png')
        print("Training history plot saved to training_history.png")
        plt.show()


def main():
    """Main training pipeline"""
    print("\n" + "=" * 60)
    print("PROJECT SPEAK - TRAINING PIPELINE")
    print("=" * 60)
    
    # Initialize model
    model = GestureRecognitionModel(
        model_name="project_speak_gesture_v1",
        input_size=63,
        num_classes=26
    )
    
    # Build model
    model.build_model(
        hidden_layers=[128, 64, 32],
        dropout_rate=0.3,
        learning_rate=0.001
    )
    
    # Generate synthetic data
    X, y = model.generate_synthetic_data(num_samples=100)
    
    # Split data
    X_train, X_temp, y_train, y_temp = train_test_split(X, y, test_size=0.3, random_state=42)
    X_val, X_test, y_val, y_test = train_test_split(X_temp, y_temp, test_size=0.5, random_state=42)
    
    print(f"\n[DATA SPLIT]")
    print(f"Training: {len(X_train)} samples")
    print(f"Validation: {len(X_val)} samples")
    print(f"Testing: {len(X_test)} samples")
    
    # Train model
    model.train(X_train, y_train, X_val, y_val, epochs=30, batch_size=32)
    
    # Evaluate
    model.evaluate(X_test, y_test)
    
    # Save model
    os.makedirs("models", exist_ok=True)
    model.save("models")
    
    # Plot training history
    model.plot_training_history()
    
    # Test prediction
    print(f"\n[TEST PREDICTIONS]")
    test_samples = X_test[:5]
    for i, sample in enumerate(test_samples):
        label, confidence = model.predict(sample)
        print(f"Sample {i+1}: {label} (confidence: {confidence:.4f})")
    
    print("\n" + "=" * 60)
    print("TRAINING COMPLETE!")
    print("=" * 60)
    print(f"Model saved to: models/{model.model_name}.h5")
    print(f"Scaler saved to: models/{model.model_name}_scaler.pkl")
    print("=" * 60)


if __name__ == "__main__":
    main()
